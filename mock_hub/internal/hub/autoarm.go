package hub

import (
	"net/http"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// Arming by location (section 7.12). Phones that take part say "home" or "away" through the
// relay. When every one of them is away, the hub asks the first few times (event everyone_left)
// and after that switches to Away itself (event auto_mode).

const (
	autoArmConfirmations = 3
	autoArmAskWindow     = 15 * time.Minute
)

func (h *Hub) autoArmRoutes(m *http.ServeMux) {
	m.HandleFunc("GET /api/v1/auto-arm", h.auth(api.RoleViewer, h.getAutoArm))
	m.HandleFunc("PUT /api/v1/auto-arm", h.auth(api.RoleAdmin, h.putAutoArm))
}

func (h *Hub) autoArmViewLocked() api.AutoArm {
	a := h.st.AutoArm
	a.Phones = 0
	for uid, devs := range h.st.Presence {
		if !h.isMemberLocked(uid) {
			continue
		}
		for _, st := range devs {
			if st != "off" {
				a.Phones++
			}
		}
	}
	return a
}

func (h *Hub) applyPresence(uid, device, state string) {
	h.mu.Lock()
	defer h.mu.Unlock()
	member := false
	for _, m := range h.st.Members {
		member = member || m.UID == uid
	}
	if !member || device == "" {
		return
	}
	if h.st.Presence == nil {
		h.st.Presence = map[string]map[string]string{}
	}
	if h.st.Presence[uid] == nil {
		h.st.Presence[uid] = map[string]string{}
	}
	h.st.Presence[uid][device] = state
	h.saveLocked()
	h.evaluatePresenceLocked(state == "home")
}

// evaluatePresenceLocked applies the rule after a change. arrived: someone just came home.
func (h *Hub) evaluatePresenceLocked(arrived bool) {
	a := &h.st.AutoArm
	if !a.Enabled {
		return
	}
	phones, home := 0, 0
	for uid, devs := range h.st.Presence {
		if !h.isMemberLocked(uid) {
			continue
		}
		for _, st := range devs {
			switch st {
			case "home":
				phones++
				home++
			case "away":
				phones++
			}
		}
	}
	switch {
	case phones > 0 && home == 0 && h.st.Mode != "away":
		if a.ConfirmationsLeft > 0 {
			if !a.AskedAt.IsZero() && time.Since(a.AskedAt) < autoArmAskWindow {
				break // already asked; more presence reports must not ask again
			}
			a.AskedAt = time.Now()
			h.createEventLocked("everyone_left", nil, 0)
		} else {
			h.setModeLocked("away", "")
			a.AutoSet = true
			h.logLocked("mode_changed", "", "", map[string]string{"mode": "away", "auto": "true"})
			h.createEventLocked("auto_mode", nil, 0)
		}
	case arrived && a.DisarmOnArrival && a.AutoSet && h.st.Mode == "away":
		h.setModeLocked("home", "")
		a.AutoSet = false
		h.logLocked("mode_changed", "", "", map[string]string{"mode": "home", "auto": "true"})
		h.createEventLocked("auto_mode", nil, 0)
	}
	h.saveLocked()
}

func (h *Hub) isMemberLocked(uid string) bool {
	for _, m := range h.st.Members {
		if m.UID == uid {
			return true
		}
	}
	return false
}

// confirmAwayLocked: someone switched to Away soon after the hub asked; one fewer question.
func (h *Hub) confirmAwayLocked() {
	a := &h.st.AutoArm
	if a.Enabled && a.ConfirmationsLeft > 0 && !a.AskedAt.IsZero() && time.Since(a.AskedAt) < autoArmAskWindow {
		a.ConfirmationsLeft--
		a.AskedAt = time.Time{}
	}
}

func (h *Hub) getAutoArm(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.autoArmViewLocked())
	return nil
}

func (h *Hub) putAutoArm(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Enabled         bool `json:"enabled"`
		DisarmOnArrival bool `json:"disarmOnArrival"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	a := &h.st.AutoArm
	if body.Enabled && !a.Enabled {
		a.ConfirmationsLeft = autoArmConfirmations // turning it on again asks again
	}
	a.Enabled, a.DisarmOnArrival = body.Enabled, body.DisarmOnArrival
	h.logLocked("auto_arm_changed", principalOf(r).UID, "", nil)
	h.saveLocked()
	api.WriteJSON(w, 200, h.autoArmViewLocked())
	return nil
}
