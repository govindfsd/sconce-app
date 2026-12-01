package hub

import (
	"context"
	"crypto/ed25519"
	"encoding/json"
	"net/http"
	"slices"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
	"sconce.dev/mockhub/internal/assets"
	"sconce.dev/mockhub/internal/rules"
)

func signEd(k ed25519.PrivateKey, msg []byte) []byte { return ed25519.Sign(k, msg) }

// Handler returns the hub HTTP handler (setup + API).
func (h *Hub) Handler() http.Handler {
	m := http.NewServeMux()
	h.setupRoutes(m)
	h.audioRoutes(m)
	h.simRoutes(m)
	h.updateRoutes(m)
	h.smsRoutes(m)
	h.autoArmRoutes(m)
	h.backupRoutes(m)
	viewer, admin := api.RoleViewer, api.RoleAdmin
	m.HandleFunc("GET /api/v1/hub", h.auth(viewer, h.getHub))
	m.HandleFunc("PATCH /api/v1/hub", h.auth(admin, h.patchHub))
	m.HandleFunc("GET /api/v1/home-key", h.auth(viewer, h.getHomeKey))
	m.HandleFunc("GET /api/v1/setup/wifi", h.auth(admin, h.getWiFi))

	m.HandleFunc("GET /api/v1/cameras", h.auth(viewer, h.listCameras))
	m.HandleFunc("POST /api/v1/cameras/adopt", h.auth(admin, h.adoptCamera))
	m.HandleFunc("GET /api/v1/cameras/{id}", h.auth(viewer, h.getCamera))
	m.HandleFunc("PATCH /api/v1/cameras/{id}", h.auth(admin, h.patchCamera))
	m.HandleFunc("DELETE /api/v1/cameras/{id}", h.auth(admin, h.deleteCamera))
	m.HandleFunc("GET /api/v1/cameras/{id}/snapshot", h.auth(viewer, h.snapshot))
	m.HandleFunc("GET /api/v1/cameras/{id}/alerts", h.auth(viewer, h.getAlerts))
	m.HandleFunc("PUT /api/v1/cameras/{id}/alerts", h.auth(admin, h.putAlerts))
	m.HandleFunc("POST /api/v1/cameras/{id}/snooze", h.auth(viewer, h.snooze))
	m.HandleFunc("POST /api/v1/cameras/{id}/record", h.auth(viewer, h.record))
	m.HandleFunc("POST /api/v1/cameras/{id}/live", h.auth(viewer, h.startLive))

	m.HandleFunc("GET /api/v1/mode", h.auth(viewer, h.getMode))
	m.HandleFunc("PUT /api/v1/mode", h.auth(admin, h.putMode))
	m.HandleFunc("GET /api/v1/modes", h.auth(viewer, h.getModes))
	m.HandleFunc("PUT /api/v1/modes/{mode}", h.auth(admin, h.putModeList))
	m.HandleFunc("GET /api/v1/me/notifications", h.auth(viewer, h.getPrefs))
	m.HandleFunc("PUT /api/v1/me/notifications", h.auth(viewer, h.putPrefs))
	m.HandleFunc("GET /api/v1/me/snoozes", h.auth(viewer, h.getSnoozes))

	m.HandleFunc("GET /api/v1/events", h.auth(viewer, h.listEvents))
	m.HandleFunc("GET /api/v1/events/{id}", h.auth(viewer, h.getEvent))
	m.HandleFunc("PATCH /api/v1/events/{id}", h.auth(admin, h.patchEvent))
	m.HandleFunc("DELETE /api/v1/events/{id}", h.auth(admin, h.deleteEvent))
	m.HandleFunc("GET /api/v1/events/{id}/thumb.jpg", h.auth(viewer, h.eventThumb))
	m.HandleFunc("GET /api/v1/events/{id}/clip.mp4", h.auth(viewer, h.eventClip))
	m.HandleFunc("GET /api/v1/storage", h.auth(viewer, h.getStorage))

	m.HandleFunc("POST /api/v1/live/{sid}/heartbeat", h.auth(viewer, h.liveHeartbeat))
	m.HandleFunc("PATCH /api/v1/live/{sid}", h.auth(viewer, h.patchLive))
	m.HandleFunc("DELETE /api/v1/live/{sid}", h.auth(viewer, h.stopLive))
	m.HandleFunc("GET /api/v1/live/{sid}/stream.mjpeg", h.auth(viewer, h.mjpegStream))
	m.HandleFunc("GET /api/v1/activity", h.auth(admin, h.getActivity))
	m.HandleFunc("GET /api/v1/ws", h.auth(viewer, h.serveWS))
	m.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) { api.WriteErr(w, api.NotFound()) })
	return m
}

// ---- views ----

func (h *Hub) hubViewLocked() api.Hub {
	sig, op := h.sim.simSignal, "Jio"
	sim := api.SIM{Present: true, Signal: &sig, Operator: &op, DataUsedThisMonthBytes: h.sim.simUsed}
	n := 0
	for _, c := range h.st.Cameras {
		if c.SetupState == "online" || c.SetupState == "connecting" || c.SetupState == "waiting_for_camera" {
			n++
		}
	}
	name := h.st.Name
	if name == "" {
		name = "Home"
	}
	path := h.sim.internetPath
	return api.Hub{
		ID: h.cfg.HubID, Name: name, APIVersion: 1, Firmware: h.hubFirmwareLocked(), Timezone: h.cfg.Timezone,
		Features:    api.Features{Person: h.cfg.Person, BLE: h.cfg.BLE, Labels: h.labelsFeature()},
		Limits:      api.Limits{MaxCameras: h.cfg.MaxCameras, MaxLiveSessions: h.cfg.MaxLiveSessions},
		Mode:        h.st.Mode,
		Internet:    api.Internet{Path: path, RelayConnected: h.sim.relayConnected, SIM: sim},
		Power:       h.sim.power,
		Storage:     api.StorageSummary{TotalBytes: storageTotal, UsedBytes: h.usedBytesLocked()},
		CameraCount: n,
	}
}

func (h *Hub) isNight(c *camRec, t time.Time) bool {
	if c.NightForce != nil {
		return *c.NightForce
	}
	l := t.In(h.loc)
	tod := l.Hour()*60 + l.Minute()
	return tod >= 18*60+30 || tod < 6*60+15
}

func (h *Hub) cameraViewLocked(c *camRec) api.Camera {
	v := c.Camera
	now := time.Now()
	v.Armed = c.SetupState == "online" && !c.Privacy && rules.Armed(c.ID, c.Alerts, h.st.Mode, h.st.Modes, now, h.loc)
	v.NightVision = c.Online && h.isNight(c, now)
	if v.Sound != nil && !v.Sound.Until.After(now) {
		v.Sound = nil
	}
	v.Talking = h.talk[c.ID] != ""
	if c.Online {
		v.LastSeenAt = &now
		snap := now.Truncate(10 * time.Second)
		v.LastSnapshotAt = &snap
	}
	return v
}

func (h *Hub) camLocked(id string) (*camRec, error) {
	for _, c := range h.st.Cameras {
		if c.ID == id {
			return c, nil
		}
	}
	return nil, api.NotFound()
}

// cameraChangedLocked broadcasts camera.updated. Caller holds h.mu.
func (h *Hub) cameraChangedLocked(c *camRec) {
	v := h.cameraViewLocked(c)
	h.lastCam[c.ID] = camKey(v)
	h.broadcastLocked("camera.updated", map[string]any{"camera": v})
}

func camKey(v api.Camera) string {
	v.LastSeenAt, v.LastSnapshotAt = nil, nil
	b, _ := json.Marshal(v)
	return string(b)
}

// minuteTicker re-broadcasts cameras whose armed or night-vision state changed
// with the clock (schedule edges, dusk), and expires snoozes.
func (h *Hub) minuteTicker(ctx context.Context) {
	t := time.NewTicker(15 * time.Second)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
			h.mu.Lock()
			for _, c := range h.st.Cameras {
				if v := h.cameraViewLocked(c); camKey(v) != h.lastCam[c.ID] {
					h.cameraChangedLocked(c)
				}
			}
			for uid, ss := range h.st.Snoozes {
				h.st.Snoozes[uid] = slices.DeleteFunc(ss, func(s api.Snooze) bool { return time.Now().After(s.SnoozedUntil) })
			}
			h.mu.Unlock()
		}
	}
}

// ---- hub ----

func (h *Hub) getHub(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.hubViewLocked())
	return nil
}

func (h *Hub) patchHub(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Name string `json:"name"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	name := strings.TrimSpace(body.Name)
	if name == "" || len(name) > 40 {
		return api.Validation("name", "Name must be 1 to 40 characters.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	h.st.Name = name
	h.logLocked("hub_renamed", principalOf(r).UID, "", map[string]string{"name": name})
	h.saveLocked()
	v := h.hubViewLocked()
	h.broadcastLocked("hub.updated", map[string]any{"hub": v})
	if h.link != nil {
		h.link.send(api.Control{Type: "status", Name: name})
	}
	api.WriteJSON(w, 200, v)
	return nil
}

func (h *Hub) getHomeKey(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	if len(h.st.HomeKeys) == 0 {
		return api.NotFound()
	}
	api.WriteJSON(w, 200, api.HomeKeyResponse{KeyID: h.st.HomeKeys[0].KeyID, Key: h.st.HomeKeys[0].Key, Previous: h.st.HomeKeys[1:]})
	return nil
}

func (h *Hub) getWiFi(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.st.WiFi == nil {
		return api.NotFound()
	}
	api.WriteJSON(w, 200, map[string]string{"ssid": h.st.WiFi.SSID, "password": h.st.WiFi.Password})
	return nil
}

// ---- cameras ----

var places = []string{"front_door", "gate", "garden", "custom"}

func (h *Hub) listCameras(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	out := []api.Camera{}
	for _, c := range h.st.Cameras {
		out = append(out, h.cameraViewLocked(c))
	}
	api.WriteJSON(w, 200, api.Items[api.Camera]{Items: out})
	return nil
}

func (h *Hub) getCamera(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	api.WriteJSON(w, 200, h.cameraViewLocked(c))
	return nil
}

type cameraPatch struct {
	Name       *string `json:"name"`
	Place      *string `json:"place"`
	PlaceLabel *string `json:"placeLabel"`
	Privacy    *bool   `json:"privacy"`
}

// errPrivate answers anything that needs the camera's eye while it is off.
func errPrivate() error {
	return api.Err(409, "CAMERA_PRIVATE", "The camera is turned off for privacy.")
}

func validateNamePlace(name, place string, label *string) error {
	if n := strings.TrimSpace(name); n == "" || len(n) > 40 {
		return api.Validation("name", "Name must be 1 to 40 characters.")
	}
	if !slices.Contains(places, place) {
		return api.Validation("place", "Place must be front_door, gate, garden or custom.")
	}
	if place == "custom" && (label == nil || strings.TrimSpace(*label) == "" || len(*label) > 40) {
		return api.Validation("placeLabel", "Enter a place name.")
	}
	return nil
}

func (h *Hub) adoptCamera(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		CameraID    string  `json:"cameraId"`
		AdoptionKey string  `json:"adoptionKey"`
		Name        string  `json:"name"`
		Place       string  `json:"place"`
		PlaceLabel  *string `json:"placeLabel"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if body.CameraID == "" || body.AdoptionKey == "" {
		return api.Validation("cameraId", "cameraId and adoptionKey are required.")
	}
	if err := validateNamePlace(body.Name, body.Place, body.PlaceLabel); err != nil {
		return err
	}
	// The mock knows the factory keys, so it can reject a wrong key at once (allowed by section 7.2).
	fi := slices.IndexFunc(h.factory, func(f FactoryCamera) bool { return f.ID == body.CameraID })
	if fi < 0 || !strings.EqualFold(h.factory[fi].Key, body.AdoptionKey) {
		return api.Err(400, "ADOPTION_KEY_INVALID", "This code does not match the camera.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if _, err := h.camLocked(body.CameraID); err == nil {
		return api.Err(409, "CONFLICT", "This camera is already added.")
	}
	if len(h.st.Cameras) >= h.cfg.MaxCameras {
		return api.Err(409, "CAMERA_LIMIT", "This hub already has the most cameras it supports.")
	}
	label := body.PlaceLabel
	if body.Place != "custom" {
		label = nil
	}
	c := &camRec{
		Camera: api.Camera{ID: body.CameraID, Name: strings.TrimSpace(body.Name), Place: body.Place, PlaceLabel: label,
			SetupState: "waiting_for_camera", Battery: api.Battery{Percent: 100}, WiFi: api.WiFiLink{RSSI: -61, Quality: "good"},
			Firmware: "0.1.0-mock"},
		Alerts:      api.Alerts{Enabled: true, Sensitivity: "medium", Schedule: api.Schedule{Windows: []api.Window{}}},
		AdoptionKey: body.AdoptionKey,
	}
	h.st.Cameras = append(h.st.Cameras, c)
	h.st.Modes.Away.CameraIDs = append(h.st.Modes.Away.CameraIDs, c.ID)
	h.st.Modes.Night.CameraIDs = append(h.st.Modes.Night.CameraIDs, c.ID)
	h.saveLocked()
	h.cameraChangedLocked(c)
	h.broadcastLocked("modes.updated", map[string]any{"modes": h.st.Modes})
	go h.simulateCameraJoin(c.ID)
	api.WriteJSON(w, 202, h.cameraViewLocked(c))
	return nil
}

// simulateCameraJoin stands in for the phone provisioning the camera over Bluetooth
// and the camera connecting to the hub (section 8).
func (h *Hub) simulateCameraJoin(id string) {
	set := func(state string) bool {
		h.mu.Lock()
		defer h.mu.Unlock()
		c, err := h.camLocked(id)
		if err != nil {
			return false
		}
		c.SetupState = state
		c.Online = state == "online"
		h.saveLocked()
		h.cameraChangedLocked(c)
		return true
	}
	time.Sleep(h.cfg.AdoptDelay / 2)
	if !set("connecting") {
		return
	}
	time.Sleep(h.cfg.AdoptDelay / 2)
	set("online")
}

func (h *Hub) patchCamera(w http.ResponseWriter, r *http.Request) error {
	var p cameraPatch
	if err := api.ReadJSON(r, &p); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	name, place, label := c.Name, c.Place, c.PlaceLabel
	if p.Name != nil {
		name = strings.TrimSpace(*p.Name)
	}
	if p.Place != nil {
		place = *p.Place
	}
	if p.PlaceLabel != nil {
		label = p.PlaceLabel
	}
	if err := validateNamePlace(name, place, label); err != nil {
		return err
	}
	if place != "custom" {
		label = nil
	}
	if name != c.Name || place != c.Place {
		h.logLocked("camera_renamed", principalOf(r).UID, c.ID, map[string]string{"name": name})
	}
	c.Name, c.Place, c.PlaceLabel = name, place, label
	if p.Privacy != nil && *p.Privacy != c.Privacy {
		c.Privacy = *p.Privacy
		h.logLocked(map[bool]string{true: "privacy_on", false: "privacy_off"}[c.Privacy], principalOf(r).UID, c.ID, nil)
		if c.Privacy {
			// Off means off: anyone watching is cut off at once.
			for id, s := range h.live {
				if s.cameraID == c.ID {
					go h.endLive(id, "privacy") // after this handler lets go of the lock
				}
			}
		}
	}
	h.saveLocked()
	h.cameraChangedLocked(c)
	api.WriteJSON(w, 200, h.cameraViewLocked(c))
	return nil
}

func (h *Hub) deleteCamera(w http.ResponseWriter, r *http.Request) error {
	id := r.PathValue("id")
	h.mu.Lock()
	defer h.mu.Unlock()
	if _, err := h.camLocked(id); err != nil {
		return err
	}
	h.st.Cameras = slices.DeleteFunc(h.st.Cameras, func(c *camRec) bool { return c.ID == id })
	for _, m := range []*api.ModeList{&h.st.Modes.Home, &h.st.Modes.Away, &h.st.Modes.Night} {
		m.CameraIDs = slices.DeleteFunc(m.CameraIDs, func(s string) bool { return s == id })
	}
	for _, e := range h.st.Events {
		if e.CameraID != nil && *e.CameraID == id {
			e.CameraRemoved = true
		}
	}
	for _, s := range h.live {
		if s.cameraID == id {
			go h.endLive(s.id, "camera_offline")
		}
	}
	delete(h.lastCam, id)
	h.saveLocked()
	h.broadcastLocked("camera.removed", map[string]string{"id": id})
	h.broadcastLocked("modes.updated", map[string]any{"modes": h.st.Modes})
	w.WriteHeader(204)
	return nil
}

// frameNow is the MJPEG frame for the current moment (all mock cameras share the loop).
func frameNow() []byte {
	i := (time.Now().UnixMilli() / (1000 / assets.FrameFPS)) % int64(len(assets.Frames))
	return assets.Frames[i]
}

func (h *Hub) snapshot(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	c, err := h.camLocked(r.PathValue("id"))
	online := err == nil && c.Online
	private := err == nil && c.Privacy
	h.mu.Unlock()
	if err != nil {
		return err
	}
	if private {
		return errPrivate()
	}
	if !online {
		return api.Err(503, "CAMERA_OFFLINE", "The camera is not connected.")
	}
	w.Header().Set("Content-Type", "image/jpeg")
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("X-Captured-At", time.Now().Format(time.RFC3339))
	_, _ = w.Write(frameNow())
	return nil
}

func (h *Hub) getAlerts(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	api.WriteJSON(w, 200, c.Alerts)
	return nil
}

func (h *Hub) putAlerts(w http.ResponseWriter, r *http.Request) error {
	var a api.Alerts
	if err := api.ReadJSON(r, &a); err != nil {
		return err
	}
	if a.Schedule.Windows == nil {
		a.Schedule.Windows = []api.Window{}
	}
	if a.Zones == nil {
		a.Zones = []api.Zone{}
	}
	if err := rules.ValidateAlerts(a); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	what := "alerts"
	if !sameZones(c.Alerts.Zones, a.Zones) {
		what = "zones"
	}
	h.logLocked(what+"_changed", principalOf(r).UID, c.ID, nil)
	c.Alerts = a
	h.saveLocked()
	h.broadcastLocked("alerts.updated", map[string]any{"cameraId": c.ID, "alerts": a})
	h.cameraChangedLocked(c)
	api.WriteJSON(w, 200, a)
	return nil
}

func (h *Hub) snooze(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Minutes *int `json:"minutes"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if body.Minutes == nil || *body.Minutes < 0 || *body.Minutes > 1440 {
		return api.Validation("minutes", "Minutes must be 0 to 1440.")
	}
	p := principalOf(r)
	id := r.PathValue("id")
	h.mu.Lock()
	defer h.mu.Unlock()
	if _, err := h.camLocked(id); err != nil {
		return err
	}
	list := slices.DeleteFunc(h.st.Snoozes[p.UID], func(s api.Snooze) bool { return s.CameraID == id })
	var until *time.Time
	if *body.Minutes > 0 {
		t := time.Now().Add(time.Duration(*body.Minutes) * time.Minute).Truncate(time.Second)
		until = &t
		list = append(list, api.Snooze{CameraID: id, SnoozedUntil: t})
	}
	h.st.Snoozes[p.UID] = list
	h.saveLocked()
	api.WriteJSON(w, 200, map[string]any{"snoozedUntil": until})
	return nil
}

func (h *Hub) getSnoozes(w http.ResponseWriter, r *http.Request) error {
	p := principalOf(r)
	h.mu.Lock()
	defer h.mu.Unlock()
	out := []api.Snooze{}
	for _, s := range h.st.Snoozes[p.UID] {
		if time.Now().Before(s.SnoozedUntil) {
			out = append(out, s)
		}
	}
	api.WriteJSON(w, 200, api.Items[api.Snooze]{Items: out})
	return nil
}

// ---- modes and notification settings ----

func (h *Hub) modeViewLocked() map[string]any {
	return map[string]any{"mode": h.st.Mode, "changedAt": h.st.ModeChangedAt, "changedBy": h.st.ModeChangedBy}
}

func (h *Hub) getMode(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.modeViewLocked())
	return nil
}

func (h *Hub) putMode(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Mode string `json:"mode"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if body.Mode != "home" && body.Mode != "away" && body.Mode != "night" {
		return api.Validation("mode", "Mode must be home, away or night.")
	}
	p := principalOf(r)
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.st.Mode != body.Mode {
		h.logLocked("mode_changed", principalOf(r).UID, "", map[string]string{"mode": body.Mode})
	}
	if body.Mode == "away" {
		h.confirmAwayLocked()
	}
	h.st.AutoArm.AutoSet = false
	h.setModeLocked(body.Mode, p.UID)
	api.WriteJSON(w, 200, h.modeViewLocked())
	return nil
}

// setModeLocked changes the mode and tells everyone. uid "" means the hub did it (7.12).
func (h *Hub) setModeLocked(mode, uid string) {
	now := time.Now()
	h.st.Mode = mode
	h.st.ModeChangedAt = &now
	h.st.ModeChangedBy = &changedBy{UID: uid}
	h.saveLocked()
	h.broadcastLocked("mode.changed", h.modeViewLocked())
	for _, c := range h.st.Cameras {
		h.cameraChangedLocked(c)
	}
}

func (h *Hub) getModes(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.st.Modes)
	return nil
}

func (h *Hub) putModeList(w http.ResponseWriter, r *http.Request) error {
	var body api.ModeList
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	list := h.st.Modes.Get(r.PathValue("mode"))
	if list == nil {
		return api.NotFound()
	}
	ids := []string{}
	for _, id := range body.CameraIDs {
		if _, err := h.camLocked(id); err != nil {
			return api.Validation("cameraIds", "Unknown camera "+id+".")
		}
		if !slices.Contains(ids, id) {
			ids = append(ids, id)
		}
	}
	list.CameraIDs = ids
	h.logLocked("modes_changed", principalOf(r).UID, "", map[string]string{"mode": r.PathValue("mode")})
	h.saveLocked()
	h.broadcastLocked("modes.updated", map[string]any{"modes": h.st.Modes})
	for _, c := range h.st.Cameras {
		h.cameraChangedLocked(c)
	}
	api.WriteJSON(w, 200, list)
	return nil
}

func (h *Hub) prefsLocked(uid string) api.NotificationPrefs {
	p, ok := h.st.Prefs[uid]
	if !ok {
		return api.DefaultNotificationPrefs()
	}
	return p
}

func (h *Hub) getPrefs(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.prefsLocked(principalOf(r).UID))
	return nil
}

func (h *Hub) putPrefs(w http.ResponseWriter, r *http.Request) error {
	var p api.NotificationPrefs
	if err := api.ReadJSON(r, &p); err != nil {
		return err
	}
	if p.Types == nil {
		return api.Validation("types", "types is required.")
	}
	for k := range p.Types {
		if !slices.Contains(api.NotificationTypes, k) {
			return api.Validation("types", "Unknown notification type "+k+".")
		}
	}
	for _, t := range api.NotificationTypes {
		if _, ok := p.Types[t]; !ok {
			p.Types[t] = true
		}
	}
	if _, err := rules.ParseClock(p.QuietHours.Start); err != nil {
		return api.Validation("quietHours.start", err.Error())
	}
	if _, err := rules.ParseClock(p.QuietHours.End); err != nil {
		return api.Validation("quietHours.end", err.Error())
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	h.st.Prefs[principalOf(r).UID] = p
	h.saveLocked()
	api.WriteJSON(w, 200, p)
	return nil
}

// ---- release and reset ----

// release wipes the hub and returns it to the unclaimed state (section 5.4).
func (h *Hub) release(forgetWiFi bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	for c := range h.clients {
		c.kick(4001, "hub released")
	}
	for _, s := range h.live {
		go h.endLive(s.id, "revoked")
	}
	wifi, jwks, ice := h.st.WiFi, h.st.JWKS, h.st.ICE
	h.st = h.freshState()
	h.fillMaps()
	h.st.JWKS, h.st.ICE = jwks, ice
	if !forgetWiFi {
		h.st.WiFi = wifi
	}
	h.setup = setupState{}
	h.lastCam = map[string]string{}
	h.saveLocked()
	if h.mdns != nil {
		h.mdns.update(h)
	}
}

// FactoryReset is the reset button: wipe everything, new certificate, forget Wi-Fi.
func (h *Hub) FactoryReset() error {
	h.release(true)
	h.mu.Lock()
	defer h.mu.Unlock()
	h.st.JWKS, h.st.ICE = nil, nil
	h.saveLocked()
	if err := h.loadCert(true); err != nil {
		return err
	}
	if h.link != nil {
		go h.link.disconnect()
	}
	if h.mdns != nil {
		h.mdns.update(h)
	}
	return nil
}

func sameZones(a, b []api.Zone) bool {
	ja, _ := json.Marshal(a)
	jb, _ := json.Marshal(b)
	return len(a) == len(b) && string(ja) == string(jb)
}
