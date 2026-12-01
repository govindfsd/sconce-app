// Package hub is the mock hub (docs/api-contract.md sections 3, 4, 7, 8, 9).
// It serves the hub API over HTTPS on the LAN and through relay tunnels, serves
// looping sample video over MJPEG and WebRTC, and raises fake events.
package hub

import (
	"context"
	"crypto/ecdsa"
	"crypto/ed25519"
	"crypto/elliptic"
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/json"
	"encoding/pem"
	"errors"
	"fmt"
	"log"
	"math/big"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"sync"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// Config configures the mock hub.
type Config struct {
	DataDir string
	// Seed makes the hub ID, claim code, identity key and camera keys repeatable.
	Seed  string
	HubID string
	// ListenAddr is the LAN HTTPS address, e.g. ":8443".
	ListenAddr string
	// RelayURL is the relay base, e.g. "ws://localhost:8080".
	RelayURL string
	MDNS     bool
	// EventInterval raises a motion (or person) event this often; 0 disables.
	EventInterval   time.Duration
	MaxCameras      int
	MaxLiveSessions int
	FactoryCameras  int
	Person          bool
	Labels          []string // what the mock pretends to recognise (person, vehicle, animal)
	BLE             bool
	// SetupStepDelay paces the fake Wi-Fi setup steps; AdoptDelay the camera joining.
	SetupStepDelay time.Duration
	AdoptDelay     time.Duration
	Timezone       string
	Firmware       string
}

// FactoryCamera is a camera "in the box": its ID and adoption key are printed on its QR.
type FactoryCamera struct {
	ID  string `json:"id"`
	Key string `json:"key"`
}

// QR returns the camera's QR payload (section 8).
func (f FactoryCamera) QR() string { return fmt.Sprintf("sconce://cam?v=1&id=%s&k=%s", f.ID, f.Key) }

// Hub is the mock hub.
type Hub struct {
	cfg      Config
	loc      *time.Location
	claim    string
	identity ed25519.PrivateKey
	factory  []FactoryCamera

	mu             sync.Mutex
	st             *hubState
	cert           tls.Certificate
	certSHA        string
	setup          setupState
	sim            simState
	live           map[string]*liveSession
	talk           map[string]string // camera ID → session ID holding the talk turn
	update         *api.Updates      // nil until an update ran
	pendingBackups map[string][]byte // sealed clips waiting for an upload link
	uploading      map[string]bool   // event IDs whose upload is under way
	ring           *ring
	clients        map[*wsClient]struct{}
	link           *relayLink
	tunnels        *tunnelListener
	mdns           *mdnsAdvert
	lastCam        map[string]string // last broadcast camera view, to send changes on schedule edges
	thumbStore     map[string][]byte
}

// hubState is persisted to hub.json.
type hubState struct {
	Claimed       bool                             `json:"claimed"`
	Owner         string                           `json:"owner"`
	Name          string                           `json:"name"`
	WiFi          *wifiConfig                      `json:"wifi"`
	Members       []api.Member                     `json:"members"`
	RevokedSIDs   map[string]int64                 `json:"revokedSids"`
	RevokedUIDs   map[string]int64                 `json:"revokedUids"`
	Mode          string                           `json:"mode"`
	ModeChangedAt *time.Time                       `json:"modeChangedAt"`
	ModeChangedBy *changedBy                       `json:"modeChangedBy"`
	Modes         api.Modes                        `json:"modes"`
	Cameras       []*camRec                        `json:"cameras"`
	Events        []*api.Event                     `json:"events"`
	EventSeq      int64                            `json:"eventSeq"`
	Prefs         map[string]api.NotificationPrefs `json:"prefs"`
	Snoozes       map[string][]api.Snooze          `json:"snoozes"`
	HomeKeys      []api.HomeKeyEntry               `json:"homeKeys"` // newest first
	JWKS          *api.JWKS                        `json:"jwks"`
	ICE           *api.TurnServers                 `json:"ice"`
	Messages      []api.SpokenMessage              `json:"messages"`
	MessageAudio  map[string][]byte                `json:"messageAudio"`
	Activity      []api.Activity                   `json:"activity"`    // newest first
	KnownPhones   map[string][]string              `json:"knownPhones"` // member → session IDs seen
	SIMSettings   api.SIMSettings                  `json:"simSettings"`
	HubFirmware   string                           `json:"hubFirmware,omitempty"` // after an update
	SMS           api.SMSSettings                  `json:"sms"`
	SMSLog        []api.SMSRecord                  `json:"smsLog"`
	AutoArm       api.AutoArm                      `json:"autoArm"`
	Backup        struct {
		Enabled bool `json:"enabled"`
		Full    bool `json:"full"`
	} `json:"backup"`
	Presence map[string]map[string]string `json:"presence"` // member → phone → home|away|off
}

type wifiConfig struct {
	SSID     string `json:"ssid"`
	Password string `json:"password"`
}

type changedBy struct {
	UID         string `json:"uid"`
	DisplayName string `json:"displayName"`
}

type camRec struct {
	api.Camera
	Alerts      api.Alerts `json:"alerts"`
	AdoptionKey string     `json:"adoptionKey"`
	NightForce  *bool      `json:"nightForce,omitempty"`
}

// simState is the simulated hardware status, changed from the debug port.
type simState struct {
	power          api.Power
	internetPath   string
	simSignal      int
	simUsed        int64
	storageBase    int64
	cardHealth     string
	relayAllowed   bool
	relayConnected bool
}

// New loads or creates a mock hub.
func New(cfg Config) (*Hub, error) {
	if cfg.HubID == "" {
		cfg.HubID = "HUB-DEV001"
	}
	if cfg.Seed == "" {
		cfg.Seed = "dev"
	}
	if cfg.MaxCameras == 0 {
		cfg.MaxCameras = 3
	}
	if cfg.MaxLiveSessions == 0 {
		cfg.MaxLiveSessions = 2
	}
	if cfg.FactoryCameras == 0 {
		cfg.FactoryCameras = 4
	}
	if cfg.Timezone == "" {
		cfg.Timezone = "Asia/Kolkata"
	}
	if cfg.Firmware == "" {
		cfg.Firmware = "0.1.0-mock"
	}
	loc, err := time.LoadLocation(cfg.Timezone)
	if err != nil {
		return nil, err
	}
	h := &Hub{
		cfg:      cfg,
		loc:      loc,
		claim:    seeded(cfg.Seed, "claim:"+cfg.HubID),
		identity: ed25519.NewKeyFromSeed(seedBytes(cfg.Seed, "identity:"+cfg.HubID)),
		live:     map[string]*liveSession{},
		talk:     map[string]string{},
		ring:     newRing(500),
		clients:  map[*wsClient]struct{}{},
		tunnels:  newTunnelListener(),
		lastCam:  map[string]string{},
		sim: simState{
			power:        api.Power{Source: "mains", BatteryPercent: 100},
			internetPath: "broadband", simSignal: 3, simUsed: 182_000_000,
			storageBase: 41_000_000_000, cardHealth: "good", relayAllowed: true,
		},
	}
	for i := 1; i <= cfg.FactoryCameras; i++ {
		id := fmt.Sprintf("CAM-DEV%03d", i)
		h.factory = append(h.factory, FactoryCamera{ID: id, Key: seeded(cfg.Seed, "adopt:"+id)})
	}
	if err := os.MkdirAll(cfg.DataDir, 0o700); err != nil {
		return nil, err
	}
	h.st = h.freshState()
	if raw, err := os.ReadFile(h.statePath()); err == nil {
		if err := json.Unmarshal(raw, h.st); err != nil {
			return nil, fmt.Errorf("hub state: %w", err)
		}
	}
	h.fillMaps()
	if err := h.loadCert(false); err != nil {
		return nil, err
	}
	return h, nil
}

func seedBytes(seed, label string) []byte {
	m := hmac.New(sha256.New, []byte(seed))
	m.Write([]byte(label))
	return m.Sum(nil)
}

func seeded(seed, label string) string { return api.B32.EncodeToString(seedBytes(seed, label)[:16]) }

func (h *Hub) freshState() *hubState {
	return &hubState{Mode: "away"}
}

func (h *Hub) fillMaps() {
	st := h.st
	if st.SIMSettings.WarnPercent == 0 {
		st.SIMSettings = api.SIMSettings{WarnPercent: 80, ResetDay: 1}
	}
	if st.RevokedSIDs == nil {
		st.RevokedSIDs = map[string]int64{}
	}
	if st.RevokedUIDs == nil {
		st.RevokedUIDs = map[string]int64{}
	}
	if st.Prefs == nil {
		st.Prefs = map[string]api.NotificationPrefs{}
	}
	if st.Snoozes == nil {
		st.Snoozes = map[string][]api.Snooze{}
	}
	if st.Mode == "" {
		st.Mode = "away"
	}
	for _, m := range []*api.ModeList{&st.Modes.Home, &st.Modes.Away, &st.Modes.Night} {
		if m.CameraIDs == nil {
			m.CameraIDs = []string{}
		}
	}
}

// ID returns the hub ID. ClaimCode returns the code printed on the sticker.
func (h *Hub) ID() string        { return h.cfg.HubID }
func (h *Hub) ClaimCode() string { return h.claim }

// QR returns the hub's sticker QR payload (section 4.1).
func (h *Hub) QR() string { return fmt.Sprintf("sconce://hub?v=1&id=%s&c=%s", h.cfg.HubID, h.claim) }

// FactoryCameras lists the cameras that can be adopted.
func (h *Hub) FactoryCameras() []FactoryCamera { return h.factory }

// CertSHA256 is the pinned certificate fingerprint.
func (h *Hub) CertSHA256() string {
	h.mu.Lock()
	defer h.mu.Unlock()
	return h.certSHA
}

func (h *Hub) statePath() string { return filepath.Join(h.cfg.DataDir, "hub.json") }

// saveLocked persists state. Caller holds h.mu.
func (h *Hub) saveLocked() {
	raw, err := json.MarshalIndent(h.st, "", "  ")
	if err != nil {
		log.Printf("hub: save: %v", err)
		return
	}
	tmp := h.statePath() + ".tmp"
	if err := os.WriteFile(tmp, raw, 0o600); err == nil {
		_ = os.Rename(tmp, h.statePath())
	}
}

// loadCert loads the hub TLS certificate or makes a new one (on first boot or factory reset).
func (h *Hub) loadCert(regenerate bool) error {
	certPath := filepath.Join(h.cfg.DataDir, "hub-cert.pem")
	keyPath := filepath.Join(h.cfg.DataDir, "hub-key.pem")
	if !regenerate {
		if c, err := tls.LoadX509KeyPair(certPath, keyPath); err == nil {
			h.cert, h.certSHA = c, api.CertSHA256(c.Certificate[0])
			return nil
		}
	}
	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	serial, _ := rand.Int(rand.Reader, big.NewInt(1<<62))
	tmpl := &x509.Certificate{
		SerialNumber: serial,
		Subject:      pkix.Name{CommonName: h.cfg.HubID + ".sconce.local"},
		DNSNames:     []string{h.cfg.HubID + ".sconce.local", h.cfg.HubID + ".local", "localhost"},
		IPAddresses:  []net.IP{net.ParseIP("127.0.0.1"), net.ParseIP("192.168.4.1")},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().AddDate(20, 0, 0),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, tmpl, &key.PublicKey, key)
	if err != nil {
		return err
	}
	kder, _ := x509.MarshalECPrivateKey(key)
	certPEM := pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der})
	keyPEM := pem.EncodeToMemory(&pem.Block{Type: "EC PRIVATE KEY", Bytes: kder})
	if err := os.WriteFile(certPath, certPEM, 0o600); err != nil {
		return err
	}
	if err := os.WriteFile(keyPath, keyPEM, 0o600); err != nil {
		return err
	}
	c, err := tls.X509KeyPair(certPEM, keyPEM)
	if err != nil {
		return err
	}
	h.cert, h.certSHA = c, api.CertSHA256(der)
	return nil
}

func (h *Hub) tlsConfig() *tls.Config {
	return &tls.Config{
		MinVersion: tls.VersionTLS12,
		NextProtos: []string{"http/1.1"},
		GetCertificate: func(*tls.ClientHelloInfo) (*tls.Certificate, error) {
			h.mu.Lock()
			defer h.mu.Unlock()
			c := h.cert
			return &c, nil
		},
	}
}

type viaRelayKey struct{}

// viaRelay reports whether the request arrived through a relay tunnel.
func viaRelay(r *http.Request) bool { v, _ := r.Context().Value(viaRelayKey{}).(bool); return v }

// Run starts the LAN server, the tunnel server, the relay link, mDNS and timers.
// It returns when ctx is cancelled.
func (h *Hub) Run(ctx context.Context) error {
	handler := h.Handler()
	ln, err := net.Listen("tcp", h.cfg.ListenAddr)
	if err != nil {
		return err
	}
	local := &http.Server{Handler: handler, TLSConfig: h.tlsConfig(), ErrorLog: quietLog(),
		ConnContext: func(c context.Context, _ net.Conn) context.Context { return context.WithValue(c, viaRelayKey{}, false) }}
	remote := &http.Server{Handler: handler, TLSConfig: h.tlsConfig(), ErrorLog: quietLog(),
		ConnContext: func(c context.Context, _ net.Conn) context.Context { return context.WithValue(c, viaRelayKey{}, true) }}
	go func() { _ = local.ServeTLS(ln, "", "") }()
	go func() { _ = remote.ServeTLS(h.tunnels, "", "") }()

	h.link = newRelayLink(h)
	go h.link.run(ctx)
	if h.cfg.MDNS {
		port := ln.Addr().(*net.TCPAddr).Port
		if m, err := startMDNS(h, port); err != nil {
			log.Printf("hub: mDNS not started: %v", err)
		} else {
			h.mu.Lock()
			h.mdns = m
			h.mu.Unlock()
		}
	}
	go h.minuteTicker(ctx)
	if h.cfg.EventInterval > 0 {
		go h.eventGenerator(ctx)
	}
	log.Printf("hub: %s listening on https://%s (cert %s…)", h.cfg.HubID, ln.Addr(), h.CertSHA256()[:16])
	<-ctx.Done()
	sctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	_ = local.Shutdown(sctx)
	_ = remote.Shutdown(sctx)
	h.mu.Lock()
	if h.mdns != nil {
		h.mdns.stop()
	}
	h.mu.Unlock()
	return nil
}

// Addr helpers for tests.
var errClosed = errors.New("closed")

func quietLog() *log.Logger { return log.New(discard{}, "", 0) }

type discard struct{}

func (discard) Write(p []byte) (int, error) { return len(p), nil }

// tunnelListener feeds relay tunnel streams into the remote HTTPS server.
type tunnelListener struct {
	ch     chan net.Conn
	closed chan struct{}
	once   sync.Once
}

func newTunnelListener() *tunnelListener {
	return &tunnelListener{ch: make(chan net.Conn, 16), closed: make(chan struct{})}
}

func (t *tunnelListener) Accept() (net.Conn, error) {
	select {
	case c := <-t.ch:
		return c, nil
	case <-t.closed:
		return nil, errClosed
	}
}

func (t *tunnelListener) Close() error {
	t.once.Do(func() { close(t.closed) })
	return nil
}

func (t *tunnelListener) Addr() net.Addr { return &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1)} }

func (t *tunnelListener) push(c net.Conn) {
	select {
	case t.ch <- c:
	case <-t.closed:
		c.Close()
	}
}
