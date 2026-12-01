package hub

import (
	"net/http"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// Firmware updates (section 7.10). The hub downloads signed images for itself and its cameras,
// installs one at a time and reports progress on the real-time channel. The mock offers a
// newer version for everything and walks through the stages on timers.

const mockNewFirmware = "0.2.0-mock"

// updateStep is how long each simulated stage takes; tests shorten it.
var updateStep = 600 * time.Millisecond

func (h *Hub) updateRoutes(m *http.ServeMux) {
	m.HandleFunc("GET /api/v1/updates", h.auth(api.RoleViewer, h.getUpdates))
	m.HandleFunc("POST /api/v1/updates/install", h.auth(api.RoleAdmin, h.installUpdates))
}

func (h *Hub) hubFirmwareLocked() string {
	if h.st.HubFirmware != "" {
		return h.st.HubFirmware
	}
	return h.cfg.Firmware
}

func (h *Hub) updatesLocked() api.Updates {
	u := api.Updates{State: "idle", Targets: []api.UpdateTarget{}}
	if h.update != nil {
		u = *h.update
		u.Targets = nil
	}
	notes := "Faster live view and fewer false alerts."
	add := func(id, name, cur string) {
		t := api.UpdateTarget{Target: id, Name: name, Current: cur}
		if cur != mockNewFirmware {
			t.Available = &api.FirmwareVersion{Version: mockNewFirmware, Notes: notes, SizeBytes: 18_000_000}
		}
		u.Targets = append(u.Targets, t)
	}
	add("hub", "", h.hubFirmwareLocked())
	for _, c := range h.st.Cameras {
		add(c.ID, c.Name, c.Firmware)
	}
	return u
}

func (h *Hub) getUpdates(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.updatesLocked())
	return nil
}

func (h *Hub) installUpdates(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Targets []string `json:"targets"` // "hub" and/or camera IDs; empty = everything that has an update
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.update != nil && h.update.State != "idle" && h.update.State != "done" && h.update.State != "failed" {
		return api.Err(409, "UPDATE_RUNNING", "An update is already running.")
	}
	want := map[string]bool{}
	for _, t := range body.Targets {
		want[t] = true
	}
	var queue []string
	// Cameras first, the hub last: the hub restarts at the end and would cut the others off.
	for _, t := range h.updatesLocked().Targets {
		if t.Target != "hub" && t.Available != nil && (len(want) == 0 || want[t.Target]) {
			if c, err := h.camLocked(t.Target); err == nil && !c.Online {
				return api.Err(503, "CAMERA_OFFLINE", "Bring "+c.Name+" online before updating it.")
			}
			queue = append(queue, t.Target)
		}
	}
	if (len(want) == 0 || want["hub"]) && h.hubFirmwareLocked() != mockNewFirmware {
		queue = append(queue, "hub")
	}
	if len(queue) == 0 {
		return api.Err(409, "CONFLICT", "Everything is up to date.")
	}
	h.logLocked("update_started", principalOf(r).UID, "", nil)
	h.update = &api.Updates{State: "downloading", Queue: queue, Current: &queue[0]}
	h.broadcastLocked("update.progress", map[string]any{"updates": h.updatesLocked()})
	go h.runUpdates(queue)
	api.WriteJSON(w, 202, h.updatesLocked())
	return nil
}

// runUpdates walks each target through download, install and restart.
func (h *Hub) runUpdates(queue []string) {
	set := func(f func(u *api.Updates)) {
		h.mu.Lock()
		f(h.update)
		h.broadcastLocked("update.progress", map[string]any{"updates": h.updatesLocked()})
		h.mu.Unlock()
	}
	for i, target := range queue {
		t := target
		set(func(u *api.Updates) { u.Current, u.Done = &t, i })
		for p := 0; p <= 100; p += 25 {
			set(func(u *api.Updates) { u.State, u.Percent = "downloading", p })
			time.Sleep(updateStep / 2)
		}
		set(func(u *api.Updates) { u.State, u.Percent = "installing", 100 })
		time.Sleep(updateStep)
		set(func(u *api.Updates) { u.State = "restarting" })
		time.Sleep(updateStep)
		h.mu.Lock()
		if t == "hub" {
			h.st.HubFirmware = mockNewFirmware
		} else if c, err := h.camLocked(t); err == nil {
			c.Firmware = mockNewFirmware
			h.cameraChangedLocked(c)
		}
		h.saveLocked()
		h.mu.Unlock()
	}
	set(func(u *api.Updates) { u.State, u.Current, u.Done, u.Percent = "done", nil, len(queue), 100 })
}

// SetUpdateStep shortens the simulated update stages (tests).
func SetUpdateStep(d time.Duration) { updateStep = d }
