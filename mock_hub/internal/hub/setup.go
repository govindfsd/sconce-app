package hub

import (
	"crypto/hmac"
	"crypto/subtle"
	"net/http"
	"slices"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// setupState is the pairing state (section 4). Lives in memory only.
type setupState struct {
	sessions  map[string]*setupSession
	latest    string
	hits      []time.Time
	failures  []time.Time
	lockUntil time.Time
	wifi      api.SetupStatus
	wifiFor   string
	nonce     []byte
	nonceAt   time.Time
	running   bool
}

type setupSession struct {
	clientNonce, hubNonce []byte
	authed                bool
	created               time.Time
}

// Fake networks the hub "sees". "NoInternet" joins but has no internet.
var fakeNetworks = []api.WiFiNetwork{
	{SSID: "Kumar Home", RSSI: -48, Secure: true, Band: "2.4GHz"},
	{SSID: "NoInternet", RSSI: -58, Secure: true, Band: "2.4GHz"},
	{SSID: "JioFiber-4a2c", RSSI: -63, Secure: true, Band: "2.4GHz"},
	{SSID: "Airtel_Xstream", RSSI: -71, Secure: true, Band: "2.4GHz"},
	{SSID: "TP-Link_Guest", RSSI: -80, Secure: false, Band: "2.4GHz"},
}

// WrongPassword is the Wi-Fi password the mock treats as wrong.
const WrongPassword = "wrongpass"

func (h *Hub) setupRoutes(m *http.ServeMux) {
	m.HandleFunc("POST /setup/v1/hello", api.Handler(h.setupHello))
	m.HandleFunc("POST /setup/v1/auth", api.Handler(h.setupAuth))
	m.HandleFunc("GET /setup/v1/networks", api.Handler(h.setupNetworks))
	m.HandleFunc("POST /setup/v1/wifi", api.Handler(h.setupWiFi))
	m.HandleFunc("GET /setup/v1/status", api.Handler(h.setupStatus))
}

// setupGateLocked applies "setup closed" and rate limits. Caller holds h.mu.
func (h *Hub) setupGateLocked(r *http.Request, counted bool) error {
	if h.st.Claimed || viaRelay(r) {
		return api.Err(404, "SETUP_CLOSED", "This hub is already set up.")
	}
	now := time.Now()
	if now.Before(h.setup.lockUntil) {
		return api.RateLimited(int(time.Until(h.setup.lockUntil).Seconds()) + 1)
	}
	if counted {
		h.setup.hits = recent(h.setup.hits, now, time.Minute)
		if len(h.setup.hits) >= 10 {
			return api.RateLimited(60)
		}
		h.setup.hits = append(h.setup.hits, now)
	}
	return nil
}

func (h *Hub) setupFailLocked() {
	now := time.Now()
	h.setup.failures = append(recent(h.setup.failures, now, 10*time.Minute), now)
	if len(h.setup.failures) >= 20 {
		h.setup.lockUntil = now.Add(10 * time.Minute)
		h.setup.failures = nil
	}
}

func recent(ts []time.Time, now time.Time, window time.Duration) []time.Time {
	out := ts[:0]
	for _, t := range ts {
		if now.Sub(t) < window {
			out = append(out, t)
		}
	}
	return out
}

func (h *Hub) setupHello(w http.ResponseWriter, r *http.Request) error {
	var req api.SetupHelloRequest
	if err := api.ReadJSON(r, &req); err != nil {
		return err
	}
	if len(req.ClientNonce) != 16 {
		return api.Validation("clientNonce", "clientNonce must be 16 bytes.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if err := h.setupGateLocked(r, true); err != nil {
		return err
	}
	if h.setup.sessions == nil {
		h.setup.sessions = map[string]*setupSession{}
	}
	id := api.RandomID("stp_")
	s := &setupSession{clientNonce: req.ClientNonce, hubNonce: api.RandomBytes(16), created: time.Now()}
	h.setup.sessions[id] = s
	h.setup.latest = id
	k := api.SetupKey(h.claim, h.cfg.HubID)
	api.WriteJSON(w, 200, api.SetupHelloResponse{
		SetupID: id, HubID: h.cfg.HubID, HubNonce: s.hubNonce, CertSHA256: h.certSHA, APIVersion: 1, BLE: h.cfg.BLE,
		Proof: api.HubSetupProof(k, s.clientNonce, s.hubNonce, h.certSHA),
	})
	return nil
}

func (h *Hub) setupAuth(w http.ResponseWriter, r *http.Request) error {
	var req api.SetupAuthRequest
	if err := api.ReadJSON(r, &req); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if err := h.setupGateLocked(r, true); err != nil {
		return err
	}
	s := h.setup.sessions[req.SetupID]
	if s == nil || time.Since(s.created) > 30*time.Minute {
		return api.Err(401, "SETUP_PROOF_INVALID", "Start setup again.")
	}
	want := api.AppSetupProof(api.SetupKey(h.claim, h.cfg.HubID), s.hubNonce, s.clientNonce)
	if !hmac.Equal(want, req.Proof) {
		h.setupFailLocked()
		return api.Err(401, "SETUP_PROOF_INVALID", "The code does not match this hub.")
	}
	s.authed = true
	w.WriteHeader(204)
	return nil
}

// authedSetupLocked returns the authenticated setup session named in the request.
func (h *Hub) authedSetupLocked(r *http.Request, id string) (*setupSession, error) {
	if err := h.setupGateLocked(r, false); err != nil {
		return nil, err
	}
	s := h.setup.sessions[id]
	if s == nil || !s.authed {
		return nil, api.Err(401, "SETUP_PROOF_INVALID", "Start setup again.")
	}
	return s, nil
}

func (h *Hub) setupNetworks(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	if _, err := h.authedSetupLocked(r, r.URL.Query().Get("setupId")); err != nil {
		return err
	}
	api.WriteJSON(w, 200, api.Items[api.WiFiNetwork]{Items: fakeNetworks})
	return nil
}

func (h *Hub) setupWiFi(w http.ResponseWriter, r *http.Request) error {
	var req api.SetupWiFiRequest
	if err := api.ReadJSON(r, &req); err != nil {
		return err
	}
	if strings.TrimSpace(req.SSID) == "" || len(req.SSID) > 32 {
		return api.Validation("ssid", "Network name must be 1 to 32 characters.")
	}
	if len(req.Password) > 63 {
		return api.Validation("password", "Password is too long.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if _, err := h.authedSetupLocked(r, req.SetupID); err != nil {
		return err
	}
	if h.setup.running {
		return api.Err(409, "CONFLICT", "The hub is already connecting.")
	}
	h.setup.running = true
	h.setup.wifiFor = req.SetupID
	h.setup.nonce = nil
	h.setup.wifi = api.SetupStatus{State: "connecting_wifi"}
	go h.runWiFiSetup(req)
	w.WriteHeader(202)
	return nil
}

func (h *Hub) setupStatus(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	id := r.URL.Query().Get("setupId")
	if _, err := h.authedSetupLocked(r, id); err != nil {
		return err
	}
	st := h.setup.wifi
	if st.State == "" || h.setup.wifiFor != id {
		st = api.SetupStatus{State: "idle"}
	}
	api.WriteJSON(w, 200, st)
	return nil
}

// runWiFiSetup walks the fake Wi-Fi steps (section 4.3).
func (h *Hub) runWiFiSetup(req api.SetupWiFiRequest) {
	step := func(state string) {
		h.mu.Lock()
		h.setup.wifi.State = state
		h.mu.Unlock()
		time.Sleep(h.cfg.SetupStepDelay)
	}
	fail := func(state string) {
		h.mu.Lock()
		h.setup.wifi.State = state
		h.setup.running = false
		h.mu.Unlock()
	}
	known := slices.IndexFunc(fakeNetworks, func(n api.WiFiNetwork) bool { return n.SSID == req.SSID }) >= 0
	step("connecting_wifi")
	if !known && !req.Hidden {
		fail("network_not_found")
		return
	}
	if req.Password == WrongPassword {
		fail("wrong_password")
		return
	}
	step("getting_address")
	step("checking_internet")
	if req.SSID == "NoInternet" {
		fail("no_internet")
		return
	}
	h.mu.Lock()
	h.st.WiFi = &wifiConfig{SSID: req.SSID, Password: req.Password}
	h.setup.wifi.State = "connecting_relay"
	h.saveLocked()
	h.mu.Unlock()
	if h.link != nil {
		h.link.wake()
	}
	deadline := time.Now().Add(15 * time.Second)
	for time.Now().Before(deadline) {
		h.mu.Lock()
		ok := h.sim.relayConnected
		h.mu.Unlock()
		if ok {
			break
		}
		time.Sleep(100 * time.Millisecond)
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	h.setup.running = false
	if !h.sim.relayConnected {
		h.setup.wifi.State = "relay_unreachable"
		return
	}
	path := h.sim.internetPath
	h.setup.nonce = api.RandomBytes(16)
	h.setup.nonceAt = time.Now()
	h.setup.wifi = api.SetupStatus{State: "ready", InternetPath: &path, SetupNonce: h.setup.nonce}
}

// verifyClaim handles claim.verify from the relay.
func (h *Hub) verifyClaim(m api.Control) api.Control {
	no := func(code string) api.Control {
		f := false
		return api.Control{Type: "claim.result", ID: m.ID, OK: &f, Error: code}
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.st.Claimed {
		return no("HUB_ALREADY_OWNED")
	}
	codeOK := subtle.ConstantTimeCompare([]byte(strings.ToUpper(m.ClaimCode)), []byte(h.claim)) == 1
	nonceOK := len(h.setup.nonce) > 0 && hmac.Equal(h.setup.nonce, m.SetupNonce) && time.Since(h.setup.nonceAt) < 30*time.Minute
	if !codeOK || !nonceOK || m.UID == "" {
		h.setupFailLocked()
		return no("CLAIM_CODE_INVALID")
	}
	h.st.Claimed = true
	h.st.Owner = m.UID
	h.st.Name = "Home"
	h.st.Members = []api.Member{{UID: m.UID, Role: api.RoleOwner}}
	h.st.Mode = "away"
	h.st.HomeKeys = nil
	h.rotateHomeKeyLocked()
	h.setup = setupState{}
	h.saveLocked()
	if h.mdns != nil {
		h.mdns.update(h)
	}
	t := true
	return api.Control{Type: "claim.result", ID: m.ID, OK: &t}
}
