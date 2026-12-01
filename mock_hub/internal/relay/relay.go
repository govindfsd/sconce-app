// Package relay is the mock relay service (docs/api-contract.md sections 5 and 6).
// It keeps state in memory and in a JSON file, and it is deliberately simple:
// one process, no database. It is a stand-in for development, not the production relay.
package relay

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/json"
	"encoding/pem"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	"github.com/coder/websocket"

	"sconce.dev/mockhub/internal/api"
)

// Config configures the relay.
type Config struct {
	DataDir string
	// PublicURL is how phones reach this relay, e.g. http://192.168.1.20:8080.
	PublicURL string
	// TurnURLs are handed out by /v1/turn-credentials (stun: or turn: URLs).
	TurnURLs   []string
	TurnSecret string
	// FirebaseEmulator accepts unsigned tokens from the Firebase Auth emulator.
	FirebaseEmulator bool
	// FirebaseProject, when set, verifies real Firebase ID tokens for that project.
	FirebaseProject string
	// FCMCredentials is a Firebase service-account JSON file; when set, pushes go to FCM too.
	FCMCredentials string
	// HubOfflineAfter is how long a hub may be disconnected before members are told.
	HubOfflineAfter time.Duration
	// R2*: Cloudflare R2 for clip backups. Without them backups go to the data folder.
	R2Account, R2Bucket, R2KeyID, R2Secret string
}

// Relay is the mock relay.
type Relay struct {
	cfg Config
	mu  sync.Mutex
	st  *state

	store ObjectStore // clip backups (R2, or the stand-in)
	local *localStore // set when the stand-in is used

	signKey *ecdsa.PrivateKey
	kid     string

	conns          map[string]*hubConn
	pendingStreams map[string]*pendingStream
	tunnelCount    map[string]int
	limiter        *limiter
	blobs          map[string]*blob
	pushLog        []PushRecord
	pushSubs       map[string]map[chan PushRecord]struct{}
	offlineTimers  map[string]*time.Timer
	fcm            *fcmSender
	firebaseKeys   *googleKeys
}

type state struct {
	Users      map[string]*User        `json:"users"`
	Hubs       map[string]*HubRec      `json:"hubs"`
	Invites    map[string]*Invite      `json:"invites"`
	SignKeyPEM string                  `json:"signKeyPem"`
	Photos     map[string][]byte       `json:"photos"`
	Backups    map[string][]*BackupRec `json:"backups"` // hub → encrypted clip backups
}

// User is an account.
type User struct {
	UID              string             `json:"uid"`
	Email            string             `json:"email"`
	EmailVerified    bool               `json:"emailVerified"`
	DisplayName      string             `json:"displayName"`
	Phone            string             `json:"phone"`
	PhotoURL         *string            `json:"photoUrl"`
	EmergencyContact *EmergencyContact  `json:"emergencyContact"`
	TokensValidAfter int64              `json:"tokensValidAfter"`
	Devices          map[string]*Device `json:"devices"`
	CreatedAt        time.Time          `json:"createdAt"`
}

// EmergencyContact is the person told when the hub sends SMS alerts (phase 2).
type EmergencyContact struct {
	Name  string `json:"name"`
	Phone string `json:"phone"`
}

// Device is a phone with a push token.
type Device struct {
	DeviceID   string    `json:"deviceId"`
	FCMToken   string    `json:"fcmToken"`
	Platform   string    `json:"platform"`
	AppVersion string    `json:"appVersion"`
	UpdatedAt  time.Time `json:"updatedAt"`
}

// HubRec is what the relay knows about a hub.
type HubRec struct {
	ID             string                `json:"id"`
	Name           string                `json:"name"`
	PublicKey      []byte                `json:"publicKey"`
	CertSHA256     string                `json:"certSha256"`
	Owner          string                `json:"owner"`
	Members        map[string]*MemberRec `json:"members"`
	LastSeenAt     *time.Time            `json:"lastSeenAt"`
	PendingRelease bool                  `json:"pendingRelease"`
	ForgetWiFi     bool                  `json:"forgetWifi"`
	OfflineAlerted bool                  `json:"offlineAlerted"`
}

// MemberRec is one member of a hub.
type MemberRec struct {
	Role             string    `json:"role"`
	JoinedAt         time.Time `json:"joinedAt"`
	NotifyHubOffline bool      `json:"notifyHubOffline"`
}

// Invite is a pending invitation.
type Invite struct {
	ID        string    `json:"id"`
	HubID     string    `json:"hubId"`
	Email     string    `json:"email"`
	Role      string    `json:"role"`
	InvitedBy string    `json:"invitedBy"`
	Status    string    `json:"status"`
	CreatedAt time.Time `json:"createdAt"`
	ExpiresAt time.Time `json:"expiresAt"`
}

type blob struct {
	hubID   string
	data    []byte
	expires time.Time
}

// New creates a relay and loads its state.
func New(cfg Config) (*Relay, error) {
	if cfg.HubOfflineAfter == 0 {
		cfg.HubOfflineAfter = 3 * time.Minute
	}
	r := &Relay{
		cfg:            cfg,
		st:             &state{Users: map[string]*User{}, Hubs: map[string]*HubRec{}, Invites: map[string]*Invite{}, Photos: map[string][]byte{}},
		conns:          map[string]*hubConn{},
		pendingStreams: map[string]*pendingStream{},
		tunnelCount:    map[string]int{},
		limiter:        newLimiter(),
		blobs:          map[string]*blob{},
		pushSubs:       map[string]map[chan PushRecord]struct{}{},
		offlineTimers:  map[string]*time.Timer{},
	}
	if err := os.MkdirAll(cfg.DataDir, 0o700); err != nil {
		return nil, err
	}
	if raw, err := os.ReadFile(r.statePath()); err == nil {
		if err := json.Unmarshal(raw, r.st); err != nil {
			return nil, err
		}
	}
	if r.st.Photos == nil {
		r.st.Photos = map[string][]byte{}
	}
	if r.st.SignKeyPEM == "" {
		k, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
		der, _ := x509.MarshalECPrivateKey(k)
		r.st.SignKeyPEM = string(pem.EncodeToMemory(&pem.Block{Type: "EC PRIVATE KEY", Bytes: der}))
	}
	blk, _ := pem.Decode([]byte(r.st.SignKeyPEM))
	k, err := x509.ParseECPrivateKey(blk.Bytes)
	if err != nil {
		return nil, err
	}
	r.signKey = k
	r.kid = jwkThumb(&k.PublicKey)
	if cfg.R2Account != "" {
		r.store = NewR2Store(cfg.R2Account, cfg.R2Bucket, cfg.R2KeyID, cfg.R2Secret)
	} else {
		r.local = &localStore{dir: cfg.DataDir + "/backups", base: strings.TrimRight(cfg.PublicURL, "/"), secret: []byte(r.st.SignKeyPEM)}
		r.store = r.local
	}
	if cfg.FCMCredentials != "" {
		f, err := newFCMSender(cfg.FCMCredentials)
		if err != nil {
			return nil, err
		}
		r.fcm = f
	}
	if cfg.FirebaseProject != "" {
		r.firebaseKeys = &googleKeys{}
	}
	r.mu.Lock()
	r.saveLocked()
	r.mu.Unlock()
	go r.sweep()
	return r, nil
}

func (r *Relay) statePath() string { return filepath.Join(r.cfg.DataDir, "relay.json") }

// saveLocked writes state to disk. Caller holds r.mu.
func (r *Relay) saveLocked() {
	raw, err := json.MarshalIndent(r.st, "", "  ")
	if err != nil {
		log.Printf("relay: save: %v", err)
		return
	}
	tmp := r.statePath() + ".tmp"
	if err := os.WriteFile(tmp, raw, 0o600); err == nil {
		_ = os.Rename(tmp, r.statePath())
	}
}

// sweep drops expired blobs and invites.
func (r *Relay) sweep() {
	for range time.Tick(time.Minute) {
		now := time.Now()
		r.mu.Lock()
		for id, b := range r.blobs {
			if now.After(b.expires) {
				delete(r.blobs, id)
			}
		}
		r.mu.Unlock()
	}
}

// Handler returns the public relay HTTP handler.
func (r *Relay) Handler() http.Handler {
	m := http.NewServeMux()
	h := api.Handler
	m.HandleFunc("GET /v1/.well-known/jwks.json", func(w http.ResponseWriter, _ *http.Request) {
		api.WriteJSON(w, 200, r.jwks())
	})
	m.HandleFunc("GET /v1/me", h(r.auth(r.getMe)))
	m.HandleFunc("PATCH /v1/me", h(r.auth(r.patchMe)))
	m.HandleFunc("DELETE /v1/me", h(r.auth(r.deleteMe)))
	m.HandleFunc("PUT /v1/me/photo", h(r.auth(r.putPhoto)))
	m.HandleFunc("DELETE /v1/me/photo", h(r.auth(r.deletePhoto)))
	m.HandleFunc("GET /v1/photos/{file}", h(r.auth(r.getPhoto)))
	m.HandleFunc("POST /v1/me/devices", h(r.auth(r.postDevice)))
	m.HandleFunc("DELETE /v1/me/devices/{deviceId}", h(r.auth(r.deleteDevice)))
	m.HandleFunc("POST /v1/me/sessions/revoke-all", h(r.auth(r.revokeAll)))
	m.HandleFunc("GET /v1/me/hubs", h(r.auth(r.myHubs)))
	m.HandleFunc("GET /v1/me/invites", h(r.auth(r.myInvites)))

	m.HandleFunc("POST /v1/hubs/claim", h(r.auth(r.claim)))
	m.HandleFunc("PATCH /v1/hubs/{hubId}", h(r.auth(r.patchHub)))
	m.HandleFunc("DELETE /v1/hubs/{hubId}", h(r.auth(r.deleteHub)))
	m.HandleFunc("POST /v1/hubs/{hubId}/token", h(r.auth(r.token)))
	m.HandleFunc("GET /v1/hubs/{hubId}/tunnel", h(r.auth(r.tunnel)))
	m.HandleFunc("GET /v1/hubs/{hubId}/members", h(r.auth(r.listMembers)))
	m.HandleFunc("PUT /v1/hubs/{hubId}/presence", h(r.auth(r.putPresence)))
	m.HandleFunc("GET /v1/hubs/{hubId}/backups", h(r.auth(r.listBackups)))
	m.HandleFunc("GET /v1/hubs/{hubId}/backups/{id}/download", h(r.auth(r.downloadBackup)))
	m.HandleFunc("PUT /v1/store/{key...}", h(func(w http.ResponseWriter, req *http.Request) error { return r.serveStore(w, req) }))
	m.HandleFunc("GET /v1/store/{key...}", h(func(w http.ResponseWriter, req *http.Request) error { return r.serveStore(w, req) }))
	m.HandleFunc("PATCH /v1/hubs/{hubId}/members/{uid}", h(r.auth(r.patchMember)))
	m.HandleFunc("DELETE /v1/hubs/{hubId}/members/{uid}", h(r.auth(r.deleteMember)))
	m.HandleFunc("POST /v1/hubs/{hubId}/invites", h(r.auth(r.createInvite)))
	m.HandleFunc("GET /v1/hubs/{hubId}/invites", h(r.auth(r.listInvites)))
	m.HandleFunc("DELETE /v1/hubs/{hubId}/invites/{inviteId}", h(r.auth(r.cancelInvite)))
	m.HandleFunc("POST /v1/invites/{inviteId}/accept", h(r.auth(r.acceptInvite)))
	m.HandleFunc("POST /v1/invites/{inviteId}/decline", h(r.auth(r.declineInvite)))
	m.HandleFunc("GET /v1/turn-credentials", h(r.auth(r.turnCredentials)))
	m.HandleFunc("GET /v1/blobs/{blobId}", h(r.auth(r.getBlob)))

	m.HandleFunc("GET /v1/hub/connect", r.hubConnect)
	m.HandleFunc("GET /v1/hub/stream/{streamId}", r.hubStream)

	// Mock only: stands in for FCM so the app and tests can receive pushes without Firebase.
	m.HandleFunc("GET /v1/dev/push-stream", h(r.auth(r.pushStream)))
	m.HandleFunc("GET /i/{inviteId}", r.invitePage)
	return m
}

// ---- authentication ----

// Principal is the signed-in account making a relay call.
type Principal struct {
	UID           string
	Email         string
	EmailVerified bool
	IssuedAt      int64
	AuthTime      int64
}

type ctxKey struct{}

func principal(req *http.Request) Principal { return req.Context().Value(ctxKey{}).(Principal) }

func (r *Relay) auth(next func(http.ResponseWriter, *http.Request) error) func(http.ResponseWriter, *http.Request) error {
	return func(w http.ResponseWriter, req *http.Request) error {
		raw, ok := strings.CutPrefix(req.Header.Get("Authorization"), "Bearer ")
		if !ok || raw == "" {
			return api.Unauthenticated()
		}
		p, err := r.verifyIDToken(req.Context(), raw)
		if err != nil {
			return err
		}
		r.mu.Lock()
		u := r.st.Users[p.UID]
		if u == nil {
			u = &User{UID: p.UID, Email: p.Email, Devices: map[string]*Device{}, CreatedAt: time.Now()}
			r.st.Users[p.UID] = u
		}
		changed := u.Email != p.Email || u.EmailVerified != p.EmailVerified
		u.Email, u.EmailVerified = p.Email, p.EmailVerified
		if changed {
			r.saveLocked()
		}
		revoked := p.IssuedAt < u.TokensValidAfter
		r.mu.Unlock()
		if revoked {
			return api.Err(401, "UNAUTHENTICATED", "This sign-in was ended. Sign in again.")
		}
		return next(w, req.WithContext(context.WithValue(req.Context(), ctxKey{}, p)))
	}
}

// ---- small helpers ----

// hubAndRole returns the hub and the caller's role, or NOT_FOUND if the caller is not a member.
// Caller holds r.mu.
func (r *Relay) hubAndRoleLocked(hubID, uid string) (*HubRec, string, error) {
	h := r.st.Hubs[hubID]
	if h == nil || h.Members[uid] == nil {
		return nil, "", api.NotFound()
	}
	return h, h.Members[uid].Role, nil
}

func (r *Relay) membersLocked(h *HubRec) []api.Member {
	out := []api.Member{}
	for uid, m := range h.Members {
		var tva int64
		if u := r.st.Users[uid]; u != nil {
			tva = u.TokensValidAfter
		}
		out = append(out, api.Member{UID: uid, Role: m.Role, TokensValidAfter: tva})
	}
	return out
}

// syncMembersLocked sends the member list to the hub if it is connected.
func (r *Relay) syncMembersLocked(h *HubRec) {
	if c := r.conns[h.ID]; c != nil {
		c.send(api.Control{Type: "members.sync", Members: r.membersLocked(h)})
	}
}

func (r *Relay) revokeLocked(hubID string, msg api.Control) {
	msg.Type = "revoke"
	if c := r.conns[hubID]; c != nil {
		c.send(msg)
	}
}

func displayName(u *User) string {
	if u == nil {
		return ""
	}
	if u.DisplayName != "" {
		return u.DisplayName
	}
	name, _, _ := strings.Cut(u.Email, "@")
	return name
}

// websocket accept options shared by the relay.
var acceptOpts = &websocket.AcceptOptions{InsecureSkipVerify: true}
