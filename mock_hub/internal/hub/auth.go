package hub

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"encoding/base64"
	"fmt"
	"math/big"
	"net/http"
	"strings"
	"time"

	"github.com/golang-jwt/jwt/v5"

	"sconce.dev/mockhub/internal/api"
)

// Principal is the member making a hub API call.
type Principal struct {
	UID  string
	Role string
	SID  string
	IAT  int64
	Exp  int64
}

type principalKey struct{}

func principalOf(r *http.Request) Principal { return r.Context().Value(principalKey{}).(Principal) }

// verifyToken checks a hub token against section 2.1.
func (h *Hub) verifyToken(raw string) (Principal, error) {
	h.mu.Lock()
	jwks := h.st.JWKS
	h.mu.Unlock()
	if jwks == nil {
		return Principal{}, api.Unauthenticated()
	}
	var claims struct {
		jwt.RegisteredClaims
		Role string `json:"role"`
		SID  string `json:"sid"`
		Off  bool   `json:"off"`
	}
	_, err := jwt.ParseWithClaims(raw, &claims, func(t *jwt.Token) (any, error) {
		kid, _ := t.Header["kid"].(string)
		for _, k := range jwks.Keys {
			if k.Kid == kid {
				return jwkPublicKey(k)
			}
		}
		return nil, fmt.Errorf("unknown kid")
	}, jwt.WithValidMethods([]string{"ES256"}), jwt.WithIssuer("sconce-relay"), jwt.WithAudience(h.cfg.HubID),
		jwt.WithExpirationRequired(), jwt.WithIssuedAt())
	if err != nil {
		if strings.Contains(err.Error(), "expired") {
			return Principal{}, api.Err(401, "TOKEN_EXPIRED", "Token expired.")
		}
		return Principal{}, api.Unauthenticated()
	}
	p := Principal{UID: claims.Subject, SID: claims.SID, IAT: claims.IssuedAt.Unix(), Exp: claims.ExpiresAt.Unix()}
	h.mu.Lock()
	defer h.mu.Unlock()
	if !h.st.Claimed {
		return Principal{}, api.Unauthenticated()
	}
	var member *api.Member
	for i := range h.st.Members {
		if h.st.Members[i].UID == p.UID {
			member = &h.st.Members[i]
		}
	}
	if member == nil || p.IAT < member.TokensValidAfter || p.IAT < h.st.RevokedUIDs[p.UID] || p.IAT < h.st.RevokedSIDs[p.SID] {
		return Principal{}, api.Unauthenticated()
	}
	// The member list is the source of truth for the role.
	p.Role = member.Role
	h.seenPhoneLocked(p.UID, p.SID)
	return p, nil
}

func jwkPublicKey(k api.JWK) (*ecdsa.PublicKey, error) {
	x, err1 := base64.RawURLEncoding.DecodeString(k.X)
	y, err2 := base64.RawURLEncoding.DecodeString(k.Y)
	if err1 != nil || err2 != nil || k.Crv != "P-256" {
		return nil, fmt.Errorf("bad jwk")
	}
	return &ecdsa.PublicKey{Curve: elliptic.P256(), X: new(big.Int).SetBytes(x), Y: new(big.Int).SetBytes(y)}, nil
}

// auth wraps a handler: requires a valid hub token and at least minRole.
func (h *Hub) auth(minRole string, next func(http.ResponseWriter, *http.Request) error) http.HandlerFunc {
	return api.Handler(func(w http.ResponseWriter, r *http.Request) error {
		raw, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
		if !ok {
			return api.Unauthenticated()
		}
		p, err := h.verifyToken(raw)
		if err != nil {
			return err
		}
		if !api.RoleAtLeast(p.Role, minRole) {
			return api.Forbidden()
		}
		return next(w, r.WithContext(context.WithValue(r.Context(), principalKey{}, p)))
	})
}

// stillValidLocked reports whether a principal is still allowed (after revocations).
// Caller holds h.mu.
func (h *Hub) stillValidLocked(p Principal) bool {
	if !h.st.Claimed {
		return false
	}
	for _, m := range h.st.Members {
		if m.UID == p.UID {
			return p.IAT >= m.TokensValidAfter && p.IAT >= h.st.RevokedUIDs[p.UID] && p.IAT >= h.st.RevokedSIDs[p.SID]
		}
	}
	return false
}

// enforceRevocationsLocked ends WebSockets and live sessions that are no longer allowed.
// Caller holds h.mu.
func (h *Hub) enforceRevocationsLocked() {
	for c := range h.clients {
		if !h.stillValidLocked(c.principal()) {
			c.kick(4001, "access ended")
		}
	}
	for _, s := range h.live {
		if !h.stillValidLocked(s.p) {
			go h.endLive(s.id, "revoked")
		}
	}
}

// applyRevoke handles a revoke control message.
func (h *Hub) applyRevoke(m api.Control) {
	h.mu.Lock()
	defer h.mu.Unlock()
	before := m.Before
	if before == 0 {
		before = time.Now().Unix() + 1
	}
	if m.UID != "" && before > h.st.RevokedUIDs[m.UID] {
		h.st.RevokedUIDs[m.UID] = before
	}
	if m.SID != "" && before > h.st.RevokedSIDs[m.SID] {
		h.st.RevokedSIDs[m.SID] = before
	}
	h.enforceRevocationsLocked()
	h.saveLocked()
}

// applyMembers handles members.sync. A removed member triggers a new home key.
func (h *Hub) applyMembers(ms []api.Member) {
	h.mu.Lock()
	defer h.mu.Unlock()
	if !h.st.Claimed {
		return
	}
	next := map[string]bool{}
	for _, m := range ms {
		next[m.UID] = true
	}
	removed := false
	for _, m := range h.st.Members {
		if !next[m.UID] {
			removed = true
			delete(h.st.Prefs, m.UID)
			delete(h.st.Snoozes, m.UID)
		}
	}
	h.membersChangedLocked(h.st.Members, ms)
	h.st.Members = ms
	if removed {
		h.rotateHomeKeyLocked()
	}
	h.enforceRevocationsLocked()
	h.saveLocked()
}

func (h *Hub) rotateHomeKeyLocked() {
	id := fmt.Sprintf("k%d", len(h.st.HomeKeys)+1)
	if n := len(h.st.HomeKeys); n > 0 {
		var last int
		fmt.Sscanf(h.st.HomeKeys[0].KeyID, "k%d", &last)
		id = fmt.Sprintf("k%d", last+1)
	}
	keys := append([]api.HomeKeyEntry{{KeyID: id, Key: api.RandomBytes(32)}}, h.st.HomeKeys...)
	if len(keys) > 3 {
		keys = keys[:3]
	}
	h.st.HomeKeys = keys
	h.broadcastLocked("hub.updated", map[string]any{"hub": h.hubViewLocked()})
}
