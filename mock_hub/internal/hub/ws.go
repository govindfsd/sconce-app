package hub

import (
	"context"
	"encoding/json"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/coder/websocket"
	"github.com/coder/websocket/wsjson"

	"sconce.dev/mockhub/internal/api"
)

// ring keeps recent real-time messages so clients can resume (section 7.7).
type ring struct {
	seq  int64
	max  int
	msgs []api.Message
}

func newRing(max int) *ring { return &ring{max: max} }

func (r *ring) add(typ string, data any) api.Message {
	r.seq++
	m := api.Message{Type: typ, Seq: r.seq, At: time.Now(), Data: data}
	r.msgs = append(r.msgs, m)
	if len(r.msgs) > r.max {
		r.msgs = r.msgs[len(r.msgs)-r.max:]
	}
	return m
}

// since returns messages after seq, or ok=false if some were already dropped.
// seq 0 means "nothing to replay": the client fetches current state itself.
func (r *ring) since(seq int64) ([]api.Message, bool) {
	if seq <= 0 || seq >= r.seq {
		return nil, seq <= r.seq
	}
	if len(r.msgs) == 0 || r.msgs[0].Seq > seq+1 {
		return nil, seq == 0 && len(r.msgs) == 0
	}
	var out []api.Message
	for _, m := range r.msgs {
		if m.Seq > seq {
			out = append(out, m)
		}
	}
	return out, true
}

type wsClient struct {
	mu     sync.Mutex
	p      Principal
	out    chan api.Message
	cancel context.CancelFunc
	ws     *websocket.Conn
	once   sync.Once
}

func (c *wsClient) principal() Principal {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.p
}

func (c *wsClient) kick(code websocket.StatusCode, reason string) {
	c.once.Do(func() {
		go func() {
			c.ws.Close(code, reason)
			c.cancel()
		}()
	})
}

// broadcastLocked sends a message to every client. Caller holds h.mu.
func (h *Hub) broadcastLocked(typ string, data any) {
	m := h.ring.add(typ, data)
	for c := range h.clients {
		select {
		case c.out <- m:
		default:
			// Too slow: drop it, it will resync on reconnect.
			c.kick(websocket.StatusTryAgainLater, "too slow")
		}
	}
}

func (h *Hub) broadcast(typ string, data any) {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.broadcastLocked(typ, data)
}

// serveWS is GET /api/v1/ws.
func (h *Hub) serveWS(w http.ResponseWriter, r *http.Request) error {
	p := principalOf(r)
	ws, err := websocket.Accept(w, r, &websocket.AcceptOptions{InsecureSkipVerify: true})
	if err != nil {
		return nil
	}
	ws.SetReadLimit(64 << 10)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	c := &wsClient{p: p, out: make(chan api.Message, 256), cancel: cancel, ws: ws}

	// First message must be subscribe.
	var sub struct {
		Type  string `json:"type"`
		Since int64  `json:"since"`
	}
	sctx, sc := context.WithTimeout(ctx, 10*time.Second)
	err = wsjson.Read(sctx, ws, &sub)
	sc()
	if err != nil || sub.Type != "subscribe" {
		ws.Close(websocket.StatusPolicyViolation, "subscribe expected")
		return nil
	}
	h.mu.Lock()
	backlog, ok := h.ring.since(sub.Since)
	current := h.ring.seq
	h.clients[c] = struct{}{}
	h.mu.Unlock()
	defer func() {
		h.mu.Lock()
		delete(h.clients, c)
		h.mu.Unlock()
		ws.Close(websocket.StatusNormalClosure, "")
	}()
	if !ok {
		backlog = []api.Message{{Type: "resync", At: time.Now()}}
	}
	backlog = append([]api.Message{{Type: "subscribed", At: time.Now(), Data: map[string]int64{"seq": current}}}, backlog...)
	for _, m := range backlog {
		if err := wsjson.Write(ctx, ws, m); err != nil {
			return nil
		}
	}

	// Reader: auth refresh and ping.
	go func() {
		defer cancel()
		for {
			var in struct {
				Type  string `json:"type"`
				Token string `json:"token"`
			}
			_, raw, err := ws.Read(ctx)
			if err != nil {
				return
			}
			if json.Unmarshal(raw, &in) != nil {
				continue
			}
			switch in.Type {
			case "ping":
				select {
				case c.out <- api.Message{Type: "pong", At: time.Now()}:
				default:
				}
			case "auth":
				np, err := h.verifyToken(strings.TrimSpace(in.Token))
				if err != nil || np.UID != c.principal().UID {
					c.kick(4001, "bad token")
					return
				}
				c.mu.Lock()
				c.p = np
				c.mu.Unlock()
			}
		}
	}()

	expiry := time.NewTicker(time.Second)
	defer expiry.Stop()
	for {
		select {
		case m := <-c.out:
			wctx, wc := context.WithTimeout(ctx, 10*time.Second)
			err := wsjson.Write(wctx, ws, m)
			wc()
			if err != nil {
				return nil
			}
		case <-expiry.C:
			if time.Now().Unix() >= c.principal().Exp {
				ws.Close(4008, "token expired")
				return nil
			}
		case <-ctx.Done():
			return nil
		}
	}
}
