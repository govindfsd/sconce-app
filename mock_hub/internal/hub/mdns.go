package hub

import (
	"github.com/grandcat/zeroconf"
)

// mdnsAdvert advertises _sconce._tcp on the LAN (section 3).
type mdnsAdvert struct{ srv *zeroconf.Server }

func txtFor(h *Hub) []string {
	claimed := "0"
	if h.st.Claimed {
		claimed = "1"
	}
	return []string{"id=" + h.cfg.HubID, "api=1", "fp=" + h.certSHA[:16], "claimed=" + claimed}
}

// startMDNS registers the service. Call without h.mu held.
func startMDNS(h *Hub, port int) (*mdnsAdvert, error) {
	h.mu.Lock()
	txt := txtFor(h)
	h.mu.Unlock()
	srv, err := zeroconf.Register("Sconce hub "+h.cfg.HubID, "_sconce._tcp", "local.", port, txt, nil)
	if err != nil {
		return nil, err
	}
	return &mdnsAdvert{srv: srv}, nil
}

// update refreshes the TXT record. Caller holds h.mu.
func (m *mdnsAdvert) update(h *Hub) { m.srv.SetText(txtFor(h)) }

func (m *mdnsAdvert) stop() { m.srv.Shutdown() }
