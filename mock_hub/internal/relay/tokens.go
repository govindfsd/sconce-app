package relay

import (
	"context"
	"crypto/ecdsa"
	"crypto/hmac"
	"crypto/rsa"
	"crypto/sha1"
	"crypto/sha256"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"fmt"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/golang-jwt/jwt/v5"

	"sconce.dev/mockhub/internal/api"
)

// HubTokenTTL and OfflineTokenTTL are the hub token lifetimes (section 2.1).
const (
	HubTokenTTL     = 300 * time.Second
	OfflineTokenTTL = 12 * time.Hour
)

func (r *Relay) mintHubToken(hubID, uid, role, sid string, offline bool) (string, time.Time, error) {
	now := time.Now()
	ttl := HubTokenTTL
	if offline {
		ttl = OfflineTokenTTL
	}
	exp := now.Add(ttl)
	claims := jwt.MapClaims{
		"iss": "sconce-relay", "aud": hubID, "sub": uid, "role": role, "sid": sid,
		"iat": now.Unix(), "exp": exp.Unix(),
	}
	if offline {
		claims["off"] = true
	}
	t := jwt.NewWithClaims(jwt.SigningMethodES256, claims)
	t.Header["kid"] = r.kid
	s, err := t.SignedString(r.signKey)
	return s, exp, err
}

func b64u(b []byte) string { return base64.RawURLEncoding.EncodeToString(b) }

func pad32(b []byte) []byte {
	out := make([]byte, 32)
	copy(out[32-len(b):], b)
	return out
}

func jwkOf(k *ecdsa.PublicKey, kid string) api.JWK {
	return api.JWK{Kty: "EC", Crv: "P-256", X: b64u(pad32(k.X.Bytes())), Y: b64u(pad32(k.Y.Bytes())), Kid: kid, Alg: "ES256", Use: "sig"}
}

// jwkThumb is the RFC 7638 thumbprint, used as kid.
func jwkThumb(k *ecdsa.PublicKey) string {
	j := jwkOf(k, "")
	s := sha256.Sum256([]byte(fmt.Sprintf(`{"crv":"P-256","kty":"EC","x":"%s","y":"%s"}`, j.X, j.Y)))
	return b64u(s[:])[:16]
}

func (r *Relay) jwks() *api.JWKS {
	return &api.JWKS{Keys: []api.JWK{jwkOf(&r.signKey.PublicKey, r.kid)}}
}

// verifyIDToken accepts, in order: mock dev tokens, Firebase emulator tokens (if enabled),
// and real Firebase ID tokens (if a project is configured).
//
// Dev token format: "dev:<uid>:<email>" or "dev:<uid>:<email>:unverified".
func (r *Relay) verifyIDToken(ctx context.Context, raw string) (Principal, error) {
	now := time.Now().Unix()
	if rest, ok := strings.CutPrefix(raw, "dev:"); ok {
		parts := strings.Split(rest, ":")
		if len(parts) < 2 || parts[0] == "" || !strings.Contains(parts[1], "@") {
			return Principal{}, api.Unauthenticated()
		}
		verified := !(len(parts) > 2 && parts[2] == "unverified")
		return Principal{UID: parts[0], Email: strings.ToLower(parts[1]), EmailVerified: verified, IssuedAt: now, AuthTime: now}, nil
	}
	var claims struct {
		Sub           string `json:"sub"`
		Email         string `json:"email"`
		EmailVerified bool   `json:"email_verified"`
		AuthTime      int64  `json:"auth_time"`
		Iat           int64  `json:"iat"`
		Exp           int64  `json:"exp"`
	}
	switch {
	case r.cfg.FirebaseEmulator:
		parts := strings.Split(raw, ".")
		if len(parts) < 2 {
			return Principal{}, api.Unauthenticated()
		}
		payload, err := base64.RawURLEncoding.DecodeString(parts[1])
		if err != nil || json.Unmarshal(payload, &claims) != nil {
			return Principal{}, api.Unauthenticated()
		}
		if claims.Exp < now {
			return Principal{}, api.Err(401, "TOKEN_EXPIRED", "Token expired.")
		}
	case r.cfg.FirebaseProject != "":
		proj := r.cfg.FirebaseProject
		t, err := jwt.Parse(raw, r.firebaseKeys.keyFunc(ctx), jwt.WithValidMethods([]string{"RS256"}),
			jwt.WithAudience(proj), jwt.WithIssuer("https://securetoken.google.com/"+proj), jwt.WithExpirationRequired())
		if err != nil {
			if strings.Contains(err.Error(), "expired") {
				return Principal{}, api.Err(401, "TOKEN_EXPIRED", "Token expired.")
			}
			return Principal{}, api.Unauthenticated()
		}
		b, _ := json.Marshal(t.Claims)
		_ = json.Unmarshal(b, &claims)
	default:
		return Principal{}, api.Unauthenticated()
	}
	if claims.Sub == "" {
		return Principal{}, api.Unauthenticated()
	}
	return Principal{UID: claims.Sub, Email: strings.ToLower(claims.Email), EmailVerified: claims.EmailVerified,
		IssuedAt: claims.Iat, AuthTime: claims.AuthTime}, nil
}

// googleKeys caches the public certificates Firebase signs ID tokens with.
type googleKeys struct {
	mu      sync.Mutex
	keys    map[string]*rsa.PublicKey
	expires time.Time
}

const googleCertsURL = "https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com"

func (g *googleKeys) keyFunc(ctx context.Context) jwt.Keyfunc {
	return func(t *jwt.Token) (any, error) {
		kid, _ := t.Header["kid"].(string)
		g.mu.Lock()
		defer g.mu.Unlock()
		if g.keys == nil || time.Now().After(g.expires) {
			if err := g.refreshLocked(ctx); err != nil {
				return nil, err
			}
		}
		k := g.keys[kid]
		if k == nil {
			return nil, fmt.Errorf("unknown kid %q", kid)
		}
		return k, nil
	}
}

func (g *googleKeys) refreshLocked(ctx context.Context) error {
	req, _ := http.NewRequestWithContext(ctx, "GET", googleCertsURL, nil)
	res, err := http.DefaultClient.Do(req)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	var certs map[string]string
	if err := json.NewDecoder(res.Body).Decode(&certs); err != nil {
		return err
	}
	keys := map[string]*rsa.PublicKey{}
	for kid, p := range certs {
		blk, _ := pem.Decode([]byte(p))
		if blk == nil {
			continue
		}
		c, err := x509.ParseCertificate(blk.Bytes)
		if err != nil {
			continue
		}
		if k, ok := c.PublicKey.(*rsa.PublicKey); ok {
			keys[kid] = k
		}
	}
	g.keys, g.expires = keys, time.Now().Add(time.Hour)
	return nil
}

// turnCredentials returns ICE servers using the coturn REST scheme (section 5.2).
func (r *Relay) turnCredentials(w http.ResponseWriter, req *http.Request) error {
	api.WriteJSON(w, 200, r.turnFor(principal(req).UID))
	return nil
}

func (r *Relay) turnFor(uid string) *api.TurnServers {
	const ttl = 3600
	out := &api.TurnServers{ICEServers: []api.ICEServer{}, TTLS: ttl}
	username := fmt.Sprintf("%d:%s", time.Now().Unix()+ttl, uid)
	m := hmac.New(sha1.New, []byte(r.cfg.TurnSecret))
	m.Write([]byte(username))
	cred := base64.StdEncoding.EncodeToString(m.Sum(nil))
	for _, u := range r.cfg.TurnURLs {
		if strings.HasPrefix(u, "turn") {
			out.ICEServers = append(out.ICEServers, api.ICEServer{URLs: []string{u}, Username: username, Credential: cred})
		} else {
			out.ICEServers = append(out.ICEServers, api.ICEServer{URLs: []string{u}})
		}
	}
	return out
}

// limiter is a sliding-window rate limiter keyed by string.
type limiter struct {
	mu   sync.Mutex
	hits map[string][]time.Time
}

func newLimiter() *limiter { return &limiter{hits: map[string][]time.Time{}} }

// allow records a hit and reports whether it is within n per window; if not, how many seconds to wait.
func (l *limiter) allow(key string, n int, window time.Duration) (int, bool) {
	l.mu.Lock()
	defer l.mu.Unlock()
	now := time.Now()
	kept := l.hits[key][:0]
	for _, t := range l.hits[key] {
		if now.Sub(t) < window {
			kept = append(kept, t)
		}
	}
	if len(kept) >= n {
		l.hits[key] = kept
		return int(window.Seconds()-now.Sub(kept[0]).Seconds()) + 1, false
	}
	l.hits[key] = append(kept, now)
	return 0, true
}

func contextTimeout(d time.Duration) (context.Context, context.CancelFunc) {
	return context.WithTimeout(context.Background(), d)
}
