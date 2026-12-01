// Package e2e runs the whole contract against the mock hub and relay, the way the app
// will: setup handshake, claim, hub tokens, local and tunnelled HTTPS with a pinned
// certificate, real-time channel, push decryption, clips, MJPEG and WebRTC live view,
// sharing and revocation.
package e2e

import (
	"bufio"
	"bytes"
	"context"
	"crypto/sha256"
	"crypto/tls"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/coder/websocket"
	"github.com/coder/websocket/wsjson"
	webrtc "github.com/pion/webrtc/v4"

	"sconce.dev/mockhub/internal/api"
	"sconce.dev/mockhub/internal/hub"
	"sconce.dev/mockhub/internal/relay"
)

const (
	owner  = "dev:uid-owner:owner@example.com"
	viewer = "dev:uid-viewer:viewer@example.com"
)

type env struct {
	t        *testing.T
	relayURL string
	hubAddr  string
	hub      *hub.Hub
	relay    *relay.Relay
	debug    *httptest.Server
	pin      string
}

func start(t *testing.T) *env {
	t.Helper()
	// Not t.TempDir: relay and hub goroutines may still write state while shutting down.
	dir, _ := os.MkdirTemp("", "sconce-e2e-")
	var stop func()
	t.Cleanup(func() {
		if stop != nil {
			stop()
		}
		time.Sleep(200 * time.Millisecond)
		_ = os.RemoveAll(dir)
	})
	rl, err := relay.New(relay.Config{DataDir: dir + "/relay", PublicURL: "http://relay.test", TurnSecret: "s", HubOfflineAfter: time.Hour})
	if err != nil {
		t.Fatal(err)
	}
	rs := httptest.NewServer(rl.Handler())
	t.Cleanup(rs.Close)
	rl.SetStoreBase(rs.URL)

	ln, _ := net.Listen("tcp", "127.0.0.1:0")
	addr := ln.Addr().String()
	ln.Close()
	h, err := hub.New(hub.Config{DataDir: dir + "/hub", Seed: "test", ListenAddr: addr,
		RelayURL: "ws" + strings.TrimPrefix(rs.URL, "http"), SetupStepDelay: 20 * time.Millisecond, AdoptDelay: 100 * time.Millisecond,
		Labels: []string{"person", "vehicle", "animal"}})
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithCancel(context.Background())
	stop = cancel
	go h.Run(ctx)
	dbg := http.NewServeMux()
	dbg.Handle("/debug/relay/", rl.DebugHandler())
	dbg.Handle("/debug/", h.DebugHandler())
	ds := httptest.NewServer(dbg)
	t.Cleanup(ds.Close)
	e := &env{t: t, relayURL: rs.URL, hubAddr: addr, hub: h, relay: rl, debug: ds}
	waitFor(t, "hub listening", func() bool {
		c, err := net.Dial("tcp", addr)
		if err == nil {
			c.Close()
		}
		return err == nil
	})
	return e
}

func waitFor(t *testing.T, what string, ok func() bool) {
	t.Helper()
	deadline := time.Now().Add(10 * time.Second)
	for time.Now().Before(deadline) {
		if ok() {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	t.Fatalf("timed out waiting for %s", what)
}

// ---- HTTP helpers ----

type resp struct {
	status int
	body   []byte
	header http.Header
}

func (r resp) json(t *testing.T, v any) {
	t.Helper()
	if err := json.Unmarshal(r.body, v); err != nil {
		t.Fatalf("decode %s: %v", r.body, err)
	}
}

func (r resp) code() string {
	var e struct {
		Error api.Error `json:"error"`
	}
	_ = json.Unmarshal(r.body, &e)
	return e.Error.Code
}

func do(t *testing.T, c *http.Client, method, url, token string, body any) resp {
	t.Helper()
	var rd io.Reader
	if body != nil {
		b, _ := json.Marshal(body)
		rd = bytes.NewReader(b)
	}
	req, _ := http.NewRequest(method, url, rd)
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	res, err := c.Do(req)
	if err != nil {
		t.Fatalf("%s %s: %v", method, url, err)
	}
	defer res.Body.Close()
	b, _ := io.ReadAll(res.Body)
	return resp{res.StatusCode, b, res.Header}
}

func must(t *testing.T, r resp, status int) resp {
	t.Helper()
	if r.status != status {
		t.Fatalf("status %d, want %d: %s", r.status, status, r.body)
	}
	return r
}

// pinnedTLS trusts exactly one certificate fingerprint, as the app does.
func pinnedTLS(pin *string) *tls.Config {
	return &tls.Config{
		InsecureSkipVerify: true, // replaced by the fingerprint check below
		ServerName:         "HUB-DEV001.sconce.local",
		VerifyConnection: func(cs tls.ConnectionState) error {
			sum := sha256.Sum256(cs.PeerCertificates[0].Raw)
			if *pin != "" && hex.EncodeToString(sum[:]) != *pin {
				return errors.New("certificate does not match the pinned fingerprint")
			}
			return nil
		},
	}
}

// localClient talks HTTPS directly to the hub (the LAN path).
func (e *env) localClient() *http.Client {
	return &http.Client{Timeout: 15 * time.Second, Transport: &http.Transport{TLSClientConfig: pinnedTLS(&e.pin)}}
}

func (e *env) localURL(p string) string { return "https://" + e.hubAddr + p }

// remoteClient talks to the hub through the relay tunnel: TLS runs inside the WebSocket.
func (e *env) remoteClient(idToken string) *http.Client {
	tr := &http.Transport{
		TLSClientConfig: pinnedTLS(&e.pin),
		DialContext: func(ctx context.Context, _, _ string) (net.Conn, error) {
			url := "ws" + strings.TrimPrefix(e.relayURL, "http") + "/v1/hubs/HUB-DEV001/tunnel"
			ws, _, err := websocket.Dial(ctx, url, &websocket.DialOptions{HTTPHeader: http.Header{"Authorization": {"Bearer " + idToken}}})
			if err != nil {
				return nil, err
			}
			ws.SetReadLimit(1 << 20)
			return api.WSConn(ws), nil
		},
	}
	return &http.Client{Timeout: 15 * time.Second, Transport: tr}
}

// The host part is ignored by the tunnel dialer.
func remoteURL(p string) string { return "https://hub.tunnel" + p }

func (e *env) hubToken(idToken, sid string) string {
	var tok struct{ Token string }
	must(e.t, do(e.t, http.DefaultClient, "POST", e.relayURL+"/v1/hubs/HUB-DEV001/token", idToken, map[string]any{"sid": sid}), 200).json(e.t, &tok)
	return tok.Token
}

// ---- the flow ----

func TestFullFlow(t *testing.T) {
	e := start(t)
	var info hub.DebugInfo
	must(t, do(t, http.DefaultClient, "GET", e.debug.URL+"/debug/state", "", nil), 200).json(t, &info)

	// 1. Scan the hub QR.
	qr := strings.TrimPrefix(info.QR, "sconce://hub?")
	vals := map[string]string{}
	for _, kv := range strings.Split(qr, "&") {
		k, v, _ := strings.Cut(kv, "=")
		vals[k] = v
	}
	hubID, claimCode := vals["id"], vals["c"]
	if hubID != "HUB-DEV001" || len(claimCode) != 26 {
		t.Fatalf("bad QR %q", info.QR)
	}

	// 2. Setup handshake (temporary Wi-Fi path). Pin is unknown until hello proves it.
	local := e.localClient()
	kSetup := api.SetupKey(claimCode, hubID)
	clientNonce := api.RandomBytes(16)
	var hello api.SetupHelloResponse
	must(t, do(t, local, "POST", e.localURL("/setup/v1/hello"), "", api.SetupHelloRequest{ClientNonce: clientNonce}), 200).json(t, &hello)
	if !bytes.Equal(hello.Proof, api.HubSetupProof(kSetup, clientNonce, hello.HubNonce, hello.CertSHA256)) {
		t.Fatal("hub proof does not verify")
	}
	e.pin = hello.CertSHA256
	// A fresh client now pins the proven certificate.
	local = e.localClient()

	// Wrong app proof is refused.
	r := do(t, local, "POST", e.localURL("/setup/v1/auth"), "", api.SetupAuthRequest{SetupID: hello.SetupID, Proof: make([]byte, 32)})
	if r.status != 401 || r.code() != "SETUP_PROOF_INVALID" {
		t.Fatalf("bad proof: %d %s", r.status, r.body)
	}
	must(t, do(t, local, "POST", e.localURL("/setup/v1/auth"), "",
		api.SetupAuthRequest{SetupID: hello.SetupID, Proof: api.AppSetupProof(kSetup, hello.HubNonce, clientNonce)}), 204)

	var nets api.Items[api.WiFiNetwork]
	must(t, do(t, local, "GET", e.localURL("/setup/v1/networks?setupId="+hello.SetupID), "", nil), 200).json(t, &nets)
	if len(nets.Items) == 0 {
		t.Fatal("no networks")
	}

	poll := func() api.SetupStatus {
		var st api.SetupStatus
		waitFor(t, "setup to finish", func() bool {
			do(t, local, "GET", e.localURL("/setup/v1/status?setupId="+hello.SetupID), "", nil).json(t, &st)
			return st.State != "connecting_wifi" && st.State != "getting_address" && st.State != "checking_internet" && st.State != "connecting_relay"
		})
		return st
	}
	// Wrong password first, then the right one.
	must(t, do(t, local, "POST", e.localURL("/setup/v1/wifi"), "", api.SetupWiFiRequest{SetupID: hello.SetupID, SSID: "Kumar Home", Password: hub.WrongPassword}), 202)
	if st := poll(); st.State != "wrong_password" {
		t.Fatalf("state %q, want wrong_password", st.State)
	}
	must(t, do(t, local, "POST", e.localURL("/setup/v1/wifi"), "", api.SetupWiFiRequest{SetupID: hello.SetupID, SSID: "Kumar Home", Password: "correct horse"}), 202)
	st := poll()
	if st.State != "ready" || len(st.SetupNonce) != 16 {
		t.Fatalf("setup state %+v", st)
	}

	// 3. Claim at the relay. An unverified email, a wrong code and a missing nonce are refused.
	claim := func(tok string, code string, nonce []byte) resp {
		return do(t, http.DefaultClient, "POST", e.relayURL+"/v1/hubs/claim", tok, map[string]any{"hubId": hubID, "claimCode": code, "setupNonce": nonce, "name": "Kumar home"})
	}
	if r := claim("dev:uid-x:x@example.com:unverified", claimCode, st.SetupNonce); r.code() != "EMAIL_NOT_VERIFIED" {
		t.Fatalf("unverified claim: %s", r.body)
	}
	if r := claim(owner, "AAAAAAAAAAAAAAAAAAAAAAAAAA", st.SetupNonce); r.code() != "CLAIM_CODE_INVALID" {
		t.Fatalf("wrong code: %s", r.body)
	}
	if r := claim(owner, claimCode, api.RandomBytes(16)); r.code() != "CLAIM_CODE_INVALID" {
		t.Fatalf("wrong nonce: %s", r.body)
	}
	must(t, claim(owner, claimCode, st.SetupNonce), 201)
	if r := claim("dev:uid-thief:thief@example.com", claimCode, st.SetupNonce); r.code() != "HUB_ALREADY_OWNED" {
		t.Fatalf("second claim: %s", r.body)
	}
	if r := do(t, local, "POST", e.localURL("/setup/v1/hello"), "", api.SetupHelloRequest{ClientNonce: clientNonce}); r.code() != "SETUP_CLOSED" {
		t.Fatalf("setup after claim: %s", r.body)
	}
	var hubs api.Items[struct {
		HubID, Role, CertSHA256 string
		Online                  bool
	}]
	must(t, do(t, http.DefaultClient, "GET", e.relayURL+"/v1/me/hubs", owner, nil), 200).json(t, &hubs)
	if len(hubs.Items) != 1 || hubs.Items[0].Role != "owner" || !hubs.Items[0].Online || hubs.Items[0].CertSHA256 != e.pin {
		t.Fatalf("my hubs: %+v", hubs)
	}

	// 4. Hub token; local and remote paths give the same answers.
	tok := e.hubToken(owner, "phone-1")
	remote := e.remoteClient(owner)
	if r := do(t, local, "GET", e.localURL("/api/v1/hub"), "", nil); r.status != 401 {
		t.Fatalf("no token: %d", r.status)
	}
	var hubLocal, hubRemote api.Hub
	must(t, do(t, local, "GET", e.localURL("/api/v1/hub"), tok, nil), 200).json(t, &hubLocal)
	must(t, do(t, remote, "GET", remoteURL("/api/v1/hub"), tok, nil), 200).json(t, &hubRemote)
	if hubLocal.ID != hubID || hubRemote.ID != hubID || !hubRemote.Internet.RelayConnected || hubLocal.Mode != "away" {
		t.Fatalf("hub: %+v / %+v", hubLocal, hubRemote)
	}
	// A tunnel to a hub whose certificate does not match the pin must fail.
	badPin := "00" + e.pin[2:]
	bad := &env{t: t, relayURL: e.relayURL, pin: badPin}
	if _, err := bad.remoteClient(owner).Get(remoteURL("/api/v1/hub")); err == nil || !strings.Contains(err.Error(), "pinned") {
		t.Fatalf("pin mismatch not detected: %v", err)
	}

	var key api.HomeKeyResponse
	must(t, do(t, remote, "GET", remoteURL("/api/v1/home-key"), tok, nil), 200).json(t, &key)
	if len(key.Key) != 32 {
		t.Fatal("home key")
	}

	// 5. Real-time channel (remote), then add a camera and watch it come online.
	ws := e.openWS(t, remote, "wss://hub.tunnel/api/v1/ws", tok)
	cam := info.FactoryCameras[0]
	r = do(t, local, "POST", e.localURL("/api/v1/cameras/adopt"), tok, map[string]any{"cameraId": cam.ID, "adoptionKey": "WRONG", "name": "Front door", "place": "front_door"})
	if r.code() != "ADOPTION_KEY_INVALID" {
		t.Fatalf("wrong adoption key: %s", r.body)
	}
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/adopt"), tok, map[string]any{"cameraId": cam.ID, "adoptionKey": cam.Key, "name": "Front door", "place": "front_door"}), 202)
	states := []string{}
	ws.until(t, func(m api.Message) bool {
		if m.Type != "camera.updated" {
			return false
		}
		var d struct{ Camera api.Camera }
		remarshal(m.Data, &d)
		states = append(states, d.Camera.SetupState)
		return d.Camera.SetupState == "online"
	})
	if states[0] != "waiting_for_camera" {
		t.Fatalf("setup states %v", states)
	}
	var cams api.Items[api.Camera]
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras"), tok, nil), 200).json(t, &cams)
	if len(cams.Items) != 1 || !cams.Items[0].Online || !cams.Items[0].Armed {
		t.Fatalf("cameras: %+v", cams.Items)
	}
	snap := must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+cam.ID+"/snapshot"), tok, nil), 200)
	if !bytes.HasPrefix(snap.body, []byte{0xff, 0xd8}) {
		t.Fatal("snapshot is not a JPEG")
	}

	// 6. Event → real-time message and push; decrypt the push and its thumbnail.
	pushes := e.pushStream(t, owner)
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]string{"type": "motion", "cameraId": cam.ID}), 201)
	var ev api.Event
	ws.until(t, func(m api.Message) bool {
		if m.Type == "event.created" {
			var d struct{ Event api.Event }
			remarshal(m.Data, &d)
			ev = d.Event
			return true
		}
		return false
	})
	if !ev.Alerted || ev.Type != "motion" || !ev.Clip.Available {
		t.Fatalf("event: %+v", ev)
	}
	var push relay.PushRecord
	select {
	case push = <-pushes:
	case <-time.After(5 * time.Second):
		t.Fatal("no push within 5 s")
	}
	if push.Data["eventId"] != ev.ID || push.Data["keyId"] != key.KeyID || push.Data["blobId"] == "" {
		t.Fatalf("push data: %+v", push.Data)
	}
	sealed, _ := base64.StdEncoding.DecodeString(push.Data["enc"])
	plain, err := api.Open(key.Key, sealed, []byte(hubID+"|"+ev.ID))
	if err != nil {
		t.Fatalf("push does not decrypt: %v", err)
	}
	var content hub.PushContent
	_ = json.Unmarshal(plain, &content)
	if content.Type != "motion" || content.CameraName == nil || *content.CameraName != "Front door" {
		t.Fatalf("push content: %s", plain)
	}
	blob := must(t, do(t, http.DefaultClient, "GET", e.relayURL+"/v1/blobs/"+push.Data["blobId"], owner, nil), 200)
	thumb, err := api.Open(key.Key, blob.body, []byte(hubID+"|"+ev.ID+"|thumb"))
	if err != nil || !bytes.HasPrefix(thumb, []byte{0xff, 0xd8}) || len(thumb) > 40_000 {
		t.Fatalf("thumbnail blob: %v, %d bytes", err, len(thumb))
	}
	if r := do(t, http.DefaultClient, "GET", e.relayURL+"/v1/blobs/"+push.Data["blobId"], "dev:uid-stranger:s@example.com", nil); r.status != 404 {
		t.Fatalf("stranger read blob: %d", r.status)
	}

	// 7. Events list and clip with Range, through the tunnel.
	var page api.Page[api.Event]
	must(t, do(t, remote, "GET", remoteURL("/api/v1/events?type=motion&cameraId="+cam.ID), tok, nil), 200).json(t, &page)
	if len(page.Items) != 1 || page.Items[0].ID != ev.ID {
		t.Fatalf("events: %+v", page)
	}
	req, _ := http.NewRequest("GET", remoteURL("/api/v1/events/"+ev.ID+"/clip.mp4"), nil)
	req.Header.Set("Authorization", "Bearer "+tok)
	req.Header.Set("Range", "bytes=0-1023")
	res, err := remote.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	head, _ := io.ReadAll(res.Body)
	res.Body.Close()
	if res.StatusCode != 206 || len(head) != 1024 || !bytes.Contains(head[:32], []byte("ftyp")) {
		t.Fatalf("clip range: %d, %d bytes", res.StatusCode, len(head))
	}

	// 8. Alert settings take effect: switch alerts off, raise motion, expect no push.
	must(t, do(t, local, "PUT", e.localURL("/api/v1/cameras/"+cam.ID+"/alerts"), tok,
		api.Alerts{Enabled: false, Sensitivity: "high", Schedule: api.Schedule{Windows: []api.Window{}}}), 200)
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]string{"type": "motion", "cameraId": cam.ID}), 201)
	select {
	case p := <-pushes:
		t.Fatalf("push with alerts off: %+v", p.Data)
	case <-time.After(500 * time.Millisecond):
	}
	// Camera offline still alerts (no arming needed).
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/cameras/"+cam.ID, "", map[string]bool{"online": false}), 200)
	select {
	case p := <-pushes:
		sealed, _ := base64.StdEncoding.DecodeString(p.Data["enc"])
		plain, _ := api.Open(key.Key, sealed, []byte(hubID+"|"+p.Data["eventId"]))
		if !strings.Contains(string(plain), "camera_offline") {
			t.Fatalf("expected camera_offline, got %s", plain)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("no camera_offline push")
	}
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/cameras/"+cam.ID, "", map[string]bool{"online": true}), 200)
	must(t, do(t, local, "PUT", e.localURL("/api/v1/cameras/"+cam.ID+"/alerts"), tok,
		api.Alerts{Enabled: true, Sensitivity: "medium", Schedule: api.Schedule{Windows: []api.Window{}}}), 200)

	// 9. Live view. MJPEG locally; refused through the relay; WebRTC through the relay.
	var ls api.LiveSession
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+cam.ID+"/live"), tok, api.LiveRequest{Transport: "mjpeg", Quality: "low"}), 201).json(t, &ls)
	frames := readMJPEG(t, local, e.localURL(*ls.MJPEGURL), tok, 3)
	if frames < 3 {
		t.Fatalf("got %d MJPEG frames", frames)
	}
	must(t, do(t, local, "POST", e.localURL("/api/v1/live/"+ls.SessionID+"/heartbeat"), tok, nil), 204)
	must(t, do(t, local, "DELETE", e.localURL("/api/v1/live/"+ls.SessionID), tok, nil), 204)
	if r := do(t, remote, "POST", remoteURL("/api/v1/cameras/"+cam.ID+"/live"), tok, api.LiveRequest{Transport: "mjpeg"}); r.code() != "TRANSPORT_NOT_ALLOWED" {
		t.Fatalf("mjpeg via relay: %s", r.body)
	}
	e.webrtcLive(t, remote, tok, cam.ID)

	// 10. Sharing: invite a viewer, who can watch but not change the mode; removal cuts access.
	var inv struct{ ID, Link string }
	must(t, do(t, http.DefaultClient, "POST", e.relayURL+"/v1/hubs/HUB-DEV001/invites", owner, map[string]string{"email": "Viewer@Example.com", "role": "viewer"}), 201).json(t, &inv)
	var mine api.Items[struct{ ID string }]
	must(t, do(t, http.DefaultClient, "GET", e.relayURL+"/v1/me/invites", viewer, nil), 200).json(t, &mine)
	if len(mine.Items) != 1 || mine.Items[0].ID != inv.ID {
		t.Fatalf("viewer invites: %+v", mine)
	}
	if r := do(t, http.DefaultClient, "POST", e.relayURL+"/v1/invites/"+inv.ID+"/accept", "dev:uid-other:other@example.com", nil); r.status != 404 {
		t.Fatalf("wrong person accepted invite: %d", r.status)
	}
	must(t, do(t, http.DefaultClient, "POST", e.relayURL+"/v1/invites/"+inv.ID+"/accept", viewer, nil), 200)
	var vtok string
	waitFor(t, "viewer synced to hub", func() bool {
		vtok = e.hubToken(viewer, "phone-2")
		return do(t, local, "GET", e.localURL("/api/v1/hub"), vtok, nil).status == 200
	})
	if r := do(t, local, "PUT", e.localURL("/api/v1/mode"), vtok, map[string]string{"mode": "home"}); r.status != 403 {
		t.Fatalf("viewer changed mode: %d", r.status)
	}
	if r := do(t, http.DefaultClient, "POST", e.relayURL+"/v1/hubs/HUB-DEV001/token", viewer, map[string]any{"sid": "x", "offline": true}); r.status != 403 {
		t.Fatalf("viewer got offline token: %d", r.status)
	}
	vws := e.openWS(t, local, "wss://"+e.hubAddr+"/api/v1/ws", vtok)
	start := time.Now()
	must(t, do(t, http.DefaultClient, "DELETE", e.relayURL+"/v1/hubs/HUB-DEV001/members/uid-viewer", owner, nil), 204)
	if code := vws.closed(t); code != 4001 {
		t.Fatalf("viewer socket closed with %d, want 4001", code)
	}
	if r := do(t, local, "GET", e.localURL("/api/v1/hub"), vtok, nil); r.status != 401 {
		t.Fatalf("removed viewer still has access: %d", r.status)
	}
	if took := time.Since(start); took > 10*time.Second {
		t.Fatalf("revocation took %v", took)
	}
	// Home key rotates when a member leaves.
	var key2 api.HomeKeyResponse
	must(t, do(t, local, "GET", e.localURL("/api/v1/home-key"), tok, nil), 200).json(t, &key2)
	if key2.KeyID == key.KeyID || len(key2.Previous) == 0 || key2.Previous[0].KeyID != key.KeyID {
		t.Fatalf("home key not rotated: %s → %s", key.KeyID, key2.KeyID)
	}

	// 11. Sign out everywhere ends the owner's hub access too.
	tok = e.hubToken(owner, "phone-1")
	must(t, do(t, local, "GET", e.localURL("/api/v1/hub"), tok, nil), 200)
	must(t, do(t, http.DefaultClient, "POST", e.relayURL+"/v1/me/sessions/revoke-all", owner, nil), 204)
	waitFor(t, "revoke-all to reach the hub", func() bool {
		return do(t, local, "GET", e.localURL("/api/v1/hub"), tok, nil).status == 401
	})
}

func remarshal(in, out any) {
	b, _ := json.Marshal(in)
	_ = json.Unmarshal(b, out)
}

// ---- real-time helpers ----

type wsConn struct {
	c    *websocket.Conn
	msgs chan api.Message
	done chan websocket.StatusCode
}

func (e *env) openWS(t *testing.T, client *http.Client, url, tok string) *wsConn {
	t.Helper()
	c, _, err := websocket.Dial(context.Background(), url, &websocket.DialOptions{HTTPClient: client,
		HTTPHeader: http.Header{"Authorization": {"Bearer " + tok}}})
	if err != nil {
		t.Fatalf("ws dial: %v", err)
	}
	t.Cleanup(func() { c.CloseNow() })
	if err := wsjson.Write(context.Background(), c, map[string]any{"type": "subscribe", "since": 0}); err != nil {
		t.Fatal(err)
	}
	w := &wsConn{c: c, msgs: make(chan api.Message, 256), done: make(chan websocket.StatusCode, 1)}
	go func() {
		for {
			var m api.Message
			if err := wsjson.Read(context.Background(), c, &m); err != nil {
				w.done <- websocket.CloseStatus(err)
				return
			}
			w.msgs <- m
		}
	}()
	first := <-w.msgs
	if first.Type != "subscribed" {
		t.Fatalf("first message %q, want subscribed", first.Type)
	}
	return w
}

func (w *wsConn) until(t *testing.T, ok func(api.Message) bool) {
	t.Helper()
	w.untilWithin(t, 10*time.Second, ok)
}

func (w *wsConn) untilWithin(t *testing.T, d time.Duration, ok func(api.Message) bool) {
	t.Helper()
	timeout := time.After(d)
	for {
		select {
		case m := <-w.msgs:
			if ok(m) {
				return
			}
		case <-timeout:
			t.Fatal("timed out waiting for a real-time message")
		}
	}
}

func (w *wsConn) closed(t *testing.T) websocket.StatusCode {
	t.Helper()
	for {
		select {
		case <-w.msgs:
		case code := <-w.done:
			return code
		case <-time.After(10 * time.Second):
			t.Fatal("socket was not closed")
		}
	}
}

func (e *env) pushStream(t *testing.T, idToken string) chan relay.PushRecord {
	t.Helper()
	url := "ws" + strings.TrimPrefix(e.relayURL, "http") + "/v1/dev/push-stream"
	c, _, err := websocket.Dial(context.Background(), url, &websocket.DialOptions{HTTPHeader: http.Header{"Authorization": {"Bearer " + idToken}}})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { c.CloseNow() })
	out := make(chan relay.PushRecord, 16)
	go func() {
		for {
			var p relay.PushRecord
			if err := wsjson.Read(context.Background(), c, &p); err != nil {
				return
			}
			out <- p
		}
	}()
	time.Sleep(50 * time.Millisecond) // let the subscription register
	return out
}

// ---- live helpers ----

func readMJPEG(t *testing.T, c *http.Client, url, tok string, want int) int {
	t.Helper()
	req, _ := http.NewRequest("GET", url, nil)
	req.Header.Set("Authorization", "Bearer "+tok)
	res, err := c.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	defer res.Body.Close()
	if !strings.HasPrefix(res.Header.Get("Content-Type"), "multipart/x-mixed-replace") {
		t.Fatalf("content type %q", res.Header.Get("Content-Type"))
	}
	br := bufio.NewReader(res.Body)
	n := 0
	for n < want {
		line, err := br.ReadString('\n')
		if err != nil {
			break
		}
		if strings.HasPrefix(line, "Content-Length:") {
			var size int
			fmt.Sscanf(strings.TrimSpace(strings.TrimPrefix(line, "Content-Length:")), "%d", &size)
			br.ReadString('\n')
			frame := make([]byte, size)
			if _, err := io.ReadFull(br, frame); err != nil || !bytes.HasPrefix(frame, []byte{0xff, 0xd8}) {
				t.Fatal("bad MJPEG frame")
			}
			n++
		}
	}
	return n
}

func (e *env) webrtcLive(t *testing.T, remote *http.Client, tok, camID string) {
	t.Helper()
	pc, err := webrtc.NewPeerConnection(webrtc.Configuration{})
	if err != nil {
		t.Fatal(err)
	}
	defer pc.Close()
	if _, err := pc.AddTransceiverFromKind(webrtc.RTPCodecTypeVideo, webrtc.RTPTransceiverInit{Direction: webrtc.RTPTransceiverDirectionRecvonly}); err != nil {
		t.Fatal(err)
	}
	got := make(chan int, 1)
	pc.OnTrack(func(tr *webrtc.TrackRemote, _ *webrtc.RTPReceiver) {
		n := 0
		for n < 20 {
			if _, _, err := tr.ReadRTP(); err != nil {
				return
			}
			n++
		}
		got <- n
	})
	offer, _ := pc.CreateOffer(nil)
	gathered := webrtc.GatheringCompletePromise(pc)
	_ = pc.SetLocalDescription(offer)
	<-gathered

	var ls api.LiveSession
	must(t, do(t, remote, "POST", remoteURL("/api/v1/cameras/"+camID+"/live"), tok,
		api.LiveRequest{Transport: "webrtc", Quality: "low", SDPOffer: pc.LocalDescription().SDP}), 201).json(t, &ls)
	if ls.SDPAnswer == nil || ls.EstKbps != 300 {
		t.Fatalf("live session: %+v", ls)
	}
	if err := pc.SetRemoteDescription(webrtc.SessionDescription{Type: webrtc.SDPTypeAnswer, SDP: *ls.SDPAnswer}); err != nil {
		t.Fatal(err)
	}
	select {
	case n := <-got:
		if n < 20 {
			t.Fatal("too few RTP packets")
		}
	case <-time.After(10 * time.Second):
		t.Fatal("no video over WebRTC within 10 s")
	}
	// Two sessions max: a third is STREAM_BUSY.
	var a api.LiveSession
	must(t, do(t, remote, "POST", remoteURL("/api/v1/cameras/"+camID+"/live"), tok, api.LiveRequest{Transport: "webrtc", SDPOffer: pc.LocalDescription().SDP}), 201).json(t, &a)
	if r := do(t, remote, "POST", remoteURL("/api/v1/cameras/"+camID+"/live"), tok, api.LiveRequest{Transport: "webrtc", SDPOffer: pc.LocalDescription().SDP}); r.code() != "STREAM_BUSY" {
		t.Fatalf("third session: %s", r.body)
	}
	must(t, do(t, remote, "DELETE", remoteURL("/api/v1/live/"+a.SessionID), tok, nil), 204)
	must(t, do(t, remote, "DELETE", remoteURL("/api/v1/live/"+ls.SessionID), tok, nil), 204)
}

// TestLiveIdleTimeout checks the SIM-data guard: with no heartbeat the hub ends the
// session after idleTimeoutS (15 s) and says why.
func TestLiveIdleTimeout(t *testing.T) {
	if testing.Short() {
		t.Skip("takes about 16 s")
	}
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	ws := e.openWS(t, local, "wss://"+e.hubAddr+"/api/v1/ws", tok)
	var ls api.LiveSession
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/live"), tok, api.LiveRequest{Transport: "mjpeg"}), 201).json(t, &ls)
	start := time.Now()
	ws.untilWithin(t, 25*time.Second, func(m api.Message) bool {
		var d struct{ SessionID, Reason string }
		remarshal(m.Data, &d)
		return m.Type == "live.ended" && d.SessionID == ls.SessionID && d.Reason == "idle"
	})
	if took := time.Since(start); took < 14*time.Second {
		t.Fatalf("ended after %v, before the idle timeout", took)
	}
	if r := do(t, local, "POST", e.localURL("/api/v1/live/"+ls.SessionID+"/heartbeat"), tok, nil); r.status != 404 {
		t.Fatalf("heartbeat after end: %d", r.status)
	}
}

// setupClaimed runs setup and claim quickly and adds one camera.
func setupClaimed(t *testing.T) (*env, string, string) {
	e := start(t)
	var info hub.DebugInfo
	must(t, do(t, http.DefaultClient, "GET", e.debug.URL+"/debug/state", "", nil), 200).json(t, &info)
	local := e.localClient()
	k := api.SetupKey(info.ClaimCode, info.HubID)
	cn := api.RandomBytes(16)
	var hello api.SetupHelloResponse
	must(t, do(t, local, "POST", e.localURL("/setup/v1/hello"), "", api.SetupHelloRequest{ClientNonce: cn}), 200).json(t, &hello)
	e.pin = hello.CertSHA256
	must(t, do(t, local, "POST", e.localURL("/setup/v1/auth"), "", api.SetupAuthRequest{SetupID: hello.SetupID, Proof: api.AppSetupProof(k, hello.HubNonce, cn)}), 204)
	must(t, do(t, local, "POST", e.localURL("/setup/v1/wifi"), "", api.SetupWiFiRequest{SetupID: hello.SetupID, SSID: "Kumar Home", Password: "pw123456"}), 202)
	var st api.SetupStatus
	waitFor(t, "ready", func() bool {
		do(t, local, "GET", e.localURL("/setup/v1/status?setupId="+hello.SetupID), "", nil).json(t, &st)
		return st.State == "ready"
	})
	must(t, do(t, http.DefaultClient, "POST", e.relayURL+"/v1/hubs/claim", owner, map[string]any{"hubId": info.HubID, "claimCode": info.ClaimCode, "setupNonce": st.SetupNonce}), 201)
	tok := e.hubToken(owner, "phone-1")
	cam := info.FactoryCameras[0]
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/adopt"), tok, map[string]any{"cameraId": cam.ID, "adoptionKey": cam.Key, "name": "Gate", "place": "gate"}), 202)
	waitFor(t, "camera online", func() bool {
		var c api.Camera
		do(t, local, "GET", e.localURL("/api/v1/cameras/"+cam.ID), tok, nil).json(t, &c)
		return c.Online
	})
	return e, tok, cam.ID
}
