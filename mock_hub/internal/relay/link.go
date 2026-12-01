package relay

import (
	"bytes"
	"context"
	"crypto/ed25519"
	"encoding/base64"
	"encoding/json"
	"log"
	"net/http"
	"sync"
	"sync/atomic"
	"time"

	"github.com/coder/websocket"
	"github.com/coder/websocket/wsjson"

	"sconce.dev/mockhub/internal/api"
)

// hubConn is one hub's control link (section 6).
type hubConn struct {
	id      string
	ws      *websocket.Conn
	out     chan api.Control
	pmu     sync.Mutex
	pending map[string]chan api.Control
}

// send queues a message without blocking (safe while holding r.mu).
func (c *hubConn) send(m api.Control) {
	select {
	case c.out <- m:
	default:
		log.Printf("relay: control queue full for %s, dropping %s", c.id, m.Type)
	}
}

// request sends m with a fresh id and waits for the reply with the same id.
func (c *hubConn) request(ctx context.Context, m api.Control, timeout time.Duration) (api.Control, error) {
	m.ID = api.RandomID("r_")
	ch := make(chan api.Control, 1)
	c.pmu.Lock()
	c.pending[m.ID] = ch
	c.pmu.Unlock()
	defer func() {
		c.pmu.Lock()
		delete(c.pending, m.ID)
		c.pmu.Unlock()
	}()
	c.send(m)
	ctx, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()
	select {
	case res := <-ch:
		return res, nil
	case <-ctx.Done():
		return api.Control{}, ctx.Err()
	}
}

func (r *Relay) verifyHubSigLocked(hubID string, pub []byte, ts int64, sig []byte) bool {
	if d := time.Now().Unix() - ts; d > 300 || d < -300 {
		return false
	}
	if h := r.st.Hubs[hubID]; h != nil && len(h.PublicKey) > 0 {
		pub = h.PublicKey
	}
	return len(pub) == ed25519.PublicKeySize && ed25519.Verify(pub, api.HubHelloMessage(hubID, ts), sig)
}

// hubConnect serves the hub's outbound control link.
func (r *Relay) hubConnect(w http.ResponseWriter, req *http.Request) {
	ws, err := websocket.Accept(w, req, acceptOpts)
	if err != nil {
		return
	}
	ws.SetReadLimit(4 << 20)
	ctx, cancel := context.WithCancel(req.Context())
	defer cancel()

	var hello api.Control
	hctx, hcancel := context.WithTimeout(ctx, 10*time.Second)
	err = wsjson.Read(hctx, ws, &hello)
	hcancel()
	if err != nil || hello.Type != "hello" || hello.HubID == "" {
		ws.Close(websocket.StatusPolicyViolation, "hello expected")
		return
	}

	r.mu.Lock()
	// Mock registry: the first key seen for a hub ID is trusted. Production uses factory registration.
	if !r.verifyHubSigLocked(hello.HubID, hello.PublicKey, hello.TS, hello.Sig) {
		r.mu.Unlock()
		ws.Close(websocket.StatusPolicyViolation, "bad hub signature")
		return
	}
	h := r.st.Hubs[hello.HubID]
	if h == nil {
		h = &HubRec{ID: hello.HubID, PublicKey: hello.PublicKey, Members: map[string]*MemberRec{}}
		r.st.Hubs[h.ID] = h
	}
	h.CertSHA256 = hello.CertSHA256
	claimed := hello.Claimed != nil && *hello.Claimed
	switch {
	case claimed && h.Owner == "":
		// The relay has no owner for it: the hub must wipe itself.
		h.PendingRelease = true
	case !claimed && h.Owner != "":
		// The hub was factory reset with its button. Drop the old owner and members.
		before := time.Now().Unix() + 1
		for uid := range h.Members {
			r.revokeLocked(h.ID, api.Control{UID: uid, Before: before})
		}
		h.Members, h.Owner, h.Name, h.PendingRelease = map[string]*MemberRec{}, "", "", false
	case !claimed:
		h.PendingRelease = false
	}
	c := &hubConn{id: h.ID, ws: ws, out: make(chan api.Control, 256), pending: map[string]chan api.Control{}}
	if old := r.conns[h.ID]; old != nil {
		old.ws.Close(websocket.StatusGoingAway, "replaced by a new connection")
	}
	r.conns[h.ID] = c
	if t := r.offlineTimers[h.ID]; t != nil {
		t.Stop()
		delete(r.offlineTimers, h.ID)
	}
	wasAlerted := h.OfflineAlerted
	h.OfflineAlerted = false
	now := time.Now()
	h.LastSeenAt = &now
	welcome := api.Control{Type: "welcome", JWKS: r.jwks(), Turn: r.turnFor("hub:" + h.ID), PendingRelease: h.PendingRelease}
	if h.Owner != "" {
		welcome.Members = r.membersLocked(h)
	}
	pendingRelease, forget := h.PendingRelease, h.ForgetWiFi
	if wasAlerted {
		r.relayPushLocked(h, "hub_online")
	}
	r.saveLocked()
	r.mu.Unlock()

	go func() { // writer
		for {
			select {
			case m := <-c.out:
				wctx, wc := context.WithTimeout(ctx, 10*time.Second)
				err := wsjson.Write(wctx, ws, m)
				wc()
				if err != nil {
					cancel()
					return
				}
			case <-ctx.Done():
				return
			}
		}
	}()
	go func() { // keep-alive: holds carrier NAT open
		t := time.NewTicker(25 * time.Second)
		defer t.Stop()
		for {
			select {
			case <-t.C:
				pctx, pc := context.WithTimeout(ctx, 10*time.Second)
				err := ws.Ping(pctx)
				pc()
				if err != nil {
					cancel()
					return
				}
			case <-ctx.Done():
				return
			}
		}
	}()
	c.send(welcome)
	if pendingRelease {
		go r.sendRelease(c, h.ID, forget)
	}
	log.Printf("relay: hub %s connected", h.ID)

	for {
		var m api.Control
		if err := wsjson.Read(ctx, ws, &m); err != nil {
			break
		}
		switch m.Type {
		case "claim.result", "release.done":
			c.pmu.Lock()
			ch := c.pending[m.ID]
			c.pmu.Unlock()
			if ch != nil {
				ch <- m
			}
		case "notify":
			r.handleNotify(c, m)
		case "backup.put", "backup.done", "backup.delete":
			r.handleBackup(c, m)
		case "status":
			// The relay keeps the hub name it was given by the app; nothing else to record.
		}
	}
	cancel()
	ws.Close(websocket.StatusNormalClosure, "")
	log.Printf("relay: hub %s disconnected", h.ID)

	r.mu.Lock()
	defer r.mu.Unlock()
	if r.conns[h.ID] == c {
		delete(r.conns, h.ID)
		now := time.Now()
		h.LastSeenAt = &now
		hubID := h.ID
		r.offlineTimers[hubID] = time.AfterFunc(r.cfg.HubOfflineAfter, func() {
			r.mu.Lock()
			defer r.mu.Unlock()
			h := r.st.Hubs[hubID]
			if h == nil || r.conns[hubID] != nil || h.Owner == "" || h.OfflineAlerted {
				return
			}
			h.OfflineAlerted = true
			r.relayPushLocked(h, "hub_offline")
			r.saveLocked()
		})
		r.saveLocked()
	}
}

// ---- tunnel (5.5) ----

type pendingStream struct {
	hubID string
	ch    chan *websocket.Conn
	done  chan struct{}
}

func (r *Relay) tunnel(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	hubID := req.PathValue("hubId")
	key := p.UID + "|" + hubID
	r.mu.Lock()
	if _, _, err := r.hubAndRoleLocked(hubID, p.UID); err != nil {
		r.mu.Unlock()
		return err
	}
	c := r.conns[hubID]
	if c == nil {
		r.mu.Unlock()
		return api.Err(503, "HUB_OFFLINE", "The hub is not connected.")
	}
	if r.tunnelCount[key] >= 6 {
		r.mu.Unlock()
		return api.RateLimited(5)
	}
	r.tunnelCount[key]++
	ps := &pendingStream{hubID: hubID, ch: make(chan *websocket.Conn, 1), done: make(chan struct{})}
	sid := api.RandomID("s_")
	r.pendingStreams[sid] = ps
	r.mu.Unlock()
	defer func() {
		r.mu.Lock()
		r.tunnelCount[key]--
		delete(r.pendingStreams, sid)
		r.mu.Unlock()
		close(ps.done)
	}()

	c.send(api.Control{Type: "stream.open", StreamID: sid})
	var hubWS *websocket.Conn
	select {
	case hubWS = <-ps.ch:
	case <-time.After(10 * time.Second):
		return api.Err(503, "HUB_OFFLINE", "The hub did not open a stream.")
	case <-req.Context().Done():
		return nil
	}
	appWS, err := websocket.Accept(w, req, acceptOpts)
	if err != nil {
		hubWS.Close(websocket.StatusInternalError, "app side failed")
		return nil
	}
	pipe(req.Context(), appWS, hubWS, 5*time.Minute)
	return nil
}

func (r *Relay) hubStream(w http.ResponseWriter, req *http.Request) {
	raw, err := base64.StdEncoding.DecodeString(req.Header.Get("X-Hub-Auth"))
	var auth api.HubAuthHeader
	if err != nil || json.Unmarshal(raw, &auth) != nil {
		api.WriteErr(w, api.Unauthenticated())
		return
	}
	r.mu.Lock()
	ok := r.verifyHubSigLocked(auth.HubID, nil, auth.TS, auth.Sig)
	ps := r.pendingStreams[req.PathValue("streamId")]
	r.mu.Unlock()
	if !ok {
		api.WriteErr(w, api.Unauthenticated())
		return
	}
	if ps == nil || ps.hubID != auth.HubID {
		api.WriteErr(w, api.NotFound())
		return
	}
	ws, err := websocket.Accept(w, req, acceptOpts)
	if err != nil {
		return
	}
	select {
	case ps.ch <- ws:
		<-ps.done
	default:
		ws.Close(websocket.StatusPolicyViolation, "stream already joined")
	}
}

// pipe copies binary frames both ways until either side closes or the link is idle.
func pipe(parent context.Context, a, b *websocket.Conn, idle time.Duration) {
	a.SetReadLimit(1 << 20)
	b.SetReadLimit(1 << 20)
	ctx, cancel := context.WithCancel(parent)
	defer cancel()
	var last atomic.Int64
	last.Store(time.Now().UnixNano())
	cp := func(src, dst *websocket.Conn) {
		defer cancel()
		for {
			typ, data, err := src.Read(ctx)
			if err != nil {
				return
			}
			last.Store(time.Now().UnixNano())
			if err := dst.Write(ctx, typ, data); err != nil {
				return
			}
		}
	}
	go cp(a, b)
	go cp(b, a)
	t := time.NewTicker(15 * time.Second)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			a.Close(websocket.StatusNormalClosure, "")
			b.Close(websocket.StatusNormalClosure, "")
			return
		case <-t.C:
			if time.Since(time.Unix(0, last.Load())) > idle {
				cancel()
			}
		}
	}
}

// ---- push ----

// PushRecord is one push delivered to one device (or to the dev push stream).
type PushRecord struct {
	UID      string            `json:"uid"`
	DeviceID string            `json:"deviceId"`
	HubID    string            `json:"hubId"`
	Data     map[string]string `json:"data"`
	At       time.Time         `json:"at"`
}

func (r *Relay) handleNotify(c *hubConn, m api.Control) {
	r.mu.Lock()
	h := r.st.Hubs[c.id]
	sent, failed := 0, 0
	if h == nil {
		r.mu.Unlock()
		return
	}
	data := map[string]string{}
	for k, v := range m.Data {
		data[k] = v
	}
	data["hubId"] = h.ID
	if len(m.Blob) > 0 {
		id := api.RandomID("blob_")
		r.blobs[id] = &blob{hubID: h.ID, data: m.Blob, expires: time.Now().Add(24 * time.Hour)}
		data["blobId"] = id
	}
	var fcmJobs []fcmJob
	for _, uid := range m.Recipients {
		if h.Members[uid] == nil {
			failed++
			continue
		}
		jobs := r.deliverLocked(h.ID, uid, data)
		fcmJobs = append(fcmJobs, jobs...)
		sent++
	}
	r.mu.Unlock()
	r.sendFCM(fcmJobs)
	ok := true
	c.send(api.Control{Type: "notify.result", ID: m.ID, OK: &ok, Sent: &sent, Failed: &failed})
}

// relayPushLocked sends a relay-generated alert (hub offline / back online).
func (r *Relay) relayPushLocked(h *HubRec, kind string) {
	data := map[string]string{"v": "1", "kind": kind, "hubId": h.ID}
	var jobs []fcmJob
	for uid, m := range h.Members {
		if m.NotifyHubOffline {
			jobs = append(jobs, r.deliverLocked(h.ID, uid, data)...)
		}
	}
	go r.sendFCM(jobs)
}

type fcmJob struct {
	token string
	data  map[string]string
}

// deliverLocked records the push for each device of uid and for dev stream subscribers.
func (r *Relay) deliverLocked(hubID, uid string, data map[string]string) []fcmJob {
	var jobs []fcmJob
	rec := PushRecord{UID: uid, HubID: hubID, Data: data, At: time.Now()}
	if u := r.st.Users[uid]; u != nil {
		for _, d := range u.Devices {
			rec.DeviceID = d.DeviceID
			r.pushLog = append(r.pushLog, rec)
			if r.fcm != nil && !bytes.HasPrefix([]byte(d.FCMToken), []byte("dev-")) {
				jobs = append(jobs, fcmJob{d.FCMToken, data})
			}
		}
	}
	rec.DeviceID = ""
	if len(r.pushLog) > 500 {
		r.pushLog = r.pushLog[len(r.pushLog)-500:]
	}
	for ch := range r.pushSubs[uid] {
		select {
		case ch <- rec:
		default:
		}
	}
	return jobs
}

func (r *Relay) sendFCM(jobs []fcmJob) {
	if r.fcm == nil {
		return
	}
	for _, j := range jobs {
		if err := r.fcm.send(context.Background(), j.token, j.data); err != nil {
			log.Printf("relay: fcm send failed: %v", err)
		}
	}
}

// pushStream is a mock-only WebSocket that delivers the same data messages FCM would.
func (r *Relay) pushStream(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	ws, err := websocket.Accept(w, req, acceptOpts)
	if err != nil {
		return nil
	}
	ch := make(chan PushRecord, 32)
	r.mu.Lock()
	if r.pushSubs[p.UID] == nil {
		r.pushSubs[p.UID] = map[chan PushRecord]struct{}{}
	}
	r.pushSubs[p.UID][ch] = struct{}{}
	r.mu.Unlock()
	defer func() {
		r.mu.Lock()
		delete(r.pushSubs[p.UID], ch)
		r.mu.Unlock()
	}()
	ctx := ws.CloseRead(req.Context())
	for {
		select {
		case rec := <-ch:
			if err := wsjson.Write(ctx, ws, rec); err != nil {
				return nil
			}
		case <-ctx.Done():
			return nil
		}
	}
}

// DebugHandler serves mock-only inspection endpoints (mounted on the debug port).
func (r *Relay) DebugHandler() http.Handler {
	m := http.NewServeMux()
	m.HandleFunc("GET /debug/relay/pushes", func(w http.ResponseWriter, req *http.Request) {
		uid := req.URL.Query().Get("uid")
		r.mu.Lock()
		out := []PushRecord{}
		for _, p := range r.pushLog {
			if uid == "" || p.UID == uid {
				out = append(out, p)
			}
		}
		r.mu.Unlock()
		api.WriteJSON(w, 200, api.Items[PushRecord]{Items: out})
	})
	m.HandleFunc("GET /debug/relay/state", func(w http.ResponseWriter, req *http.Request) {
		r.mu.Lock()
		defer r.mu.Unlock()
		online := map[string]bool{}
		for id := range r.conns {
			online[id] = true
		}
		api.WriteJSON(w, 200, map[string]any{"users": r.st.Users, "hubs": r.st.Hubs, "invites": r.st.Invites, "online": online})
	})
	return m
}
