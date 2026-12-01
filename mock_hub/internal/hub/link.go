package hub

import (
	"context"
	"crypto/ed25519"
	"encoding/base64"
	"encoding/json"
	"log"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/coder/websocket"
	"github.com/coder/websocket/wsjson"

	"sconce.dev/mockhub/internal/api"
)

// relayLink is the hub's outbound control link (section 6).
type relayLink struct {
	h      *Hub
	wakeCh chan struct{}
	mu     sync.Mutex
	out    chan api.Control
	drop   context.CancelFunc
}

func newRelayLink(h *Hub) *relayLink {
	return &relayLink{h: h, wakeCh: make(chan struct{}, 1)}
}

// wake makes the link try to connect now.
func (l *relayLink) wake() {
	select {
	case l.wakeCh <- struct{}{}:
	default:
	}
}

// disconnect drops the current connection (used to simulate an outage).
func (l *relayLink) disconnect() {
	l.mu.Lock()
	defer l.mu.Unlock()
	if l.drop != nil {
		l.drop()
	}
}

// send queues a message; it is dropped if the link is down.
func (l *relayLink) send(m api.Control) bool {
	l.mu.Lock()
	out := l.out
	l.mu.Unlock()
	if out == nil {
		return false
	}
	select {
	case out <- m:
		return true
	default:
		return false
	}
}

func (l *relayLink) run(ctx context.Context) {
	backoff := time.Second
	for ctx.Err() == nil {
		l.h.mu.Lock()
		allowed := l.h.st.WiFi != nil && l.h.sim.relayAllowed && l.h.sim.internetPath != "none"
		l.h.mu.Unlock()
		if allowed {
			start := time.Now()
			err := l.connect(ctx)
			if err != nil && ctx.Err() == nil {
				log.Printf("hub: relay link: %v", err)
			}
			if time.Since(start) > 30*time.Second {
				backoff = time.Second
			}
		}
		select {
		case <-ctx.Done():
			return
		case <-l.wakeCh:
			backoff = time.Second
		case <-time.After(backoff):
			if backoff < time.Minute {
				backoff *= 2
			}
		}
	}
}

func (h *Hub) signedHello() (int64, []byte) {
	ts := time.Now().Unix()
	return ts, signEd(h.identity, api.HubHelloMessage(h.cfg.HubID, ts))
}

func (l *relayLink) connect(parent context.Context) error {
	h := l.h
	ctx, cancel := context.WithCancel(parent)
	defer cancel()
	ws, _, err := websocket.Dial(ctx, strings.TrimRight(h.cfg.RelayURL, "/")+"/v1/hub/connect", nil)
	if err != nil {
		return err
	}
	ws.SetReadLimit(4 << 20)
	defer ws.Close(websocket.StatusNormalClosure, "")
	ts, sig := h.signedHello()
	h.mu.Lock()
	claimed := h.st.Claimed
	hello := api.Control{Type: "hello", HubID: h.cfg.HubID, PublicKey: []byte(h.identity.Public().(ed25519.PublicKey)), TS: ts, Sig: sig,
		Firmware: h.cfg.Firmware, CertSHA256: h.certSHA, Claimed: &claimed}
	h.mu.Unlock()
	if err := wsjson.Write(ctx, ws, hello); err != nil {
		return err
	}
	var welcome api.Control
	if err := wsjson.Read(ctx, ws, &welcome); err != nil || welcome.Type != "welcome" {
		return err
	}

	out := make(chan api.Control, 64)
	l.mu.Lock()
	l.out, l.drop = out, cancel
	l.mu.Unlock()
	defer func() {
		l.mu.Lock()
		l.out, l.drop = nil, nil
		l.mu.Unlock()
		h.mu.Lock()
		h.sim.relayConnected = false
		h.broadcastLocked("hub.updated", map[string]any{"hub": h.hubViewLocked()})
		h.mu.Unlock()
	}()

	h.mu.Lock()
	h.st.JWKS = welcome.JWKS
	h.st.ICE = welcome.Turn
	h.sim.relayConnected = true
	h.saveLocked()
	h.broadcastLocked("hub.updated", map[string]any{"hub": h.hubViewLocked()})
	h.mu.Unlock()
	if welcome.Members != nil {
		h.applyMembers(welcome.Members)
	}
	log.Printf("hub: connected to relay")

	go func() {
		for {
			select {
			case m := <-out:
				if err := wsjson.Write(ctx, ws, m); err != nil {
					cancel()
					return
				}
			case <-ctx.Done():
				return
			}
		}
	}()

	for {
		var m api.Control
		if err := wsjson.Read(ctx, ws, &m); err != nil {
			return nil
		}
		switch m.Type {
		case "claim.verify":
			l.send(h.verifyClaim(m))
		case "members.sync":
			h.applyMembers(m.Members)
		case "backup.url":
			h.backupURL(m)
		case "presence":
			h.applyPresence(m.UID, m.DeviceID, m.State)
		case "revoke":
			h.applyRevoke(m)
		case "stream.open":
			go l.openStream(ctx, m.StreamID)
		case "release":
			h.release(m.ForgetWiFi)
			l.send(api.Control{Type: "release.done", ID: m.ID})
		case "turn":
			h.mu.Lock()
			h.st.ICE = m.Turn
			h.mu.Unlock()
		case "notify.result":
		}
	}
}

// openStream dials the relay for one tunnel and hands it to the remote HTTPS server.
func (l *relayLink) openStream(ctx context.Context, id string) {
	h := l.h
	ts, sig := h.signedHello()
	auth, _ := json.Marshal(api.HubAuthHeader{HubID: h.cfg.HubID, TS: ts, Sig: sig})
	hdr := http.Header{"X-Hub-Auth": {base64.StdEncoding.EncodeToString(auth)}}
	ws, _, err := websocket.Dial(ctx, strings.TrimRight(h.cfg.RelayURL, "/")+"/v1/hub/stream/"+id, &websocket.DialOptions{HTTPHeader: hdr})
	if err != nil {
		log.Printf("hub: stream %s: %v", id, err)
		return
	}
	ws.SetReadLimit(1 << 20)
	h.tunnels.push(api.WSConn(ws))
}
