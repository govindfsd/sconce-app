package hub

import (
	"bytes"
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"math/rand/v2"
	"net/http"
	"slices"
	"strconv"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
	"sconce.dev/mockhub/internal/assets"
	"sconce.dev/mockhub/internal/rules"
)

const (
	storageTotal = int64(125_000_000_000) // a 128 GB card after formatting
	dailyBytes   = int64(5_000_000_000)   // assumed recording per day, for the retention estimate
	maxEvents    = 500
)

// EventTypes are the hub event types (section 7.4) and whether each needs a camera and has a clip.
var EventTypes = map[string]struct{ camera, clip bool }{
	"motion": {true, true}, "person": {true, true}, "tamper": {true, true}, "manual": {true, true},
	"camera_offline": {true, false}, "camera_battery_low": {true, false},
	"hub_on_battery": {false, false}, "hub_internet_lost": {false, false}, "storage_low": {false, false},
	"sim_data_high": {false, false}, "everyone_left": {false, false}, "auto_mode": {false, false},
}

func (h *Hub) usedBytesLocked() int64 {
	used := h.sim.storageBase
	for _, e := range h.st.Events {
		used += e.Clip.SizeBytes
	}
	return used
}

func (h *Hub) storageLocked() api.Storage {
	var important int64
	for _, e := range h.st.Events {
		if e.Important {
			important += e.Clip.SizeBytes
		}
	}
	usable := storageTotal*90/100 - important
	days := int(usable / dailyBytes)
	oldest := time.Now().AddDate(0, 0, -min(days, 30)).Truncate(time.Hour)
	return api.Storage{
		TotalBytes: storageTotal, UsedBytes: h.usedBytesLocked(), ImportantBytes: important,
		ImportantLimitBytes: storageTotal / 5, CardHealth: h.sim.cardHealth,
		Retention: api.Retention{EstimatedDays: &days, Basis: "last_7_days", OldestClipAt: &oldest},
		Policy:    api.StoragePolicy{CleanupAtPercent: 90, CleanupToPercent: 85},
	}
}

func (h *Hub) getStorage(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.storageLocked())
	return nil
}

// RaiseEvent creates an event as the real hub would after detection, and sends alerts.
// cameraID is empty for hub events.
// ErrOutsideZones: the movement was outside the camera's activity zones, so no event.
var ErrOutsideZones = errors.New("movement outside the activity zones")

// RaiseEvent makes an event as if the camera saw it. at, when set, is where the movement was
// (fractions of the picture); movement outside the camera's activity zones makes no event.
func (h *Hub) RaiseEvent(typ, cameraID string, at *[2]float64, labels ...string) (*api.Event, error) {
	kind, ok := EventTypes[typ]
	if !ok {
		return nil, api.Validation("type", "Unknown event type "+typ+".")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if !h.st.Claimed {
		return nil, api.Err(409, "CONFLICT", "The hub is not set up yet.")
	}
	var cam *camRec
	if kind.camera {
		if cameraID == "" {
			for _, c := range h.st.Cameras {
				if c.Online && (!c.Privacy || !capturing(typ)) {
					cam = c
					break
				}
			}
			if cam == nil {
				return nil, api.Err(409, "CONFLICT", "No online camera to raise the event on.")
			}
		} else {
			c, err := h.camLocked(cameraID)
			if err != nil {
				return nil, err
			}
			cam = c
		}
		if cam.Privacy && capturing(typ) {
			return nil, errPrivate()
		}
		if at != nil && (typ == "motion" || typ == "person") && !rules.InActiveArea(cam.Alerts.Zones, at[0], at[1]) {
			return nil, ErrOutsideZones
		}
	}
	for _, l := range labels {
		if !slices.Contains(h.cfg.Labels, l) {
			return nil, api.Validation("labels", "This hub does not recognise "+l+".")
		}
	}
	return h.createLabelledEventLocked(typ, labels, cam, 0), nil
}

// capturing types need the camera's picture, so a camera in privacy mode never makes them.
// Health events (offline, battery) still come: the person should know the camera is unwell.
func capturing(typ string) bool {
	return typ == "motion" || typ == "person" || typ == "tamper" || typ == "manual"
}

// createEventLocked stores an event, broadcasts it and sends pushes. Caller holds h.mu.
func (h *Hub) labelsFeature() []string {
	if h.cfg.Labels == nil {
		return []string{}
	}
	return h.cfg.Labels
}

// randomLabels: what the mock "recognised" in movement it raises on its timer.
func (h *Hub) randomLabels() []string {
	if len(h.cfg.Labels) == 0 {
		return nil
	}
	switch rand.IntN(5) {
	case 0, 1:
		return []string{h.cfg.Labels[0]}
	case 2, 3:
		return []string{h.cfg.Labels[rand.IntN(len(h.cfg.Labels))]}
	}
	return nil // movement it could not put a name to
}

func (h *Hub) createEventLocked(typ string, cam *camRec, seconds int) *api.Event {
	return h.createLabelledEventLocked(typ, nil, cam, seconds)
}

// createLabelledEventLocked is createEventLocked with what the hub recognised (motion only).
func (h *Hub) createLabelledEventLocked(typ string, labels []string, cam *camRec, seconds int) *api.Event {
	kind := EventTypes[typ]
	now := time.Now().Truncate(time.Second)
	h.st.EventSeq++
	e := &api.Event{
		ID: api.RandomID("evt_"), Seq: h.st.EventSeq, Type: typ, Labels: []string{},
		StartedAt: now, ModeAtEvent: h.st.Mode, Thumbnail: kind.camera,
	}
	if typ == "person" {
		e.Labels = []string{"person"}
	}
	if typ == "motion" && len(labels) > 0 {
		e.Labels = labels
	}
	if kind.clip {
		end := now.Add(assets.ClipDurationS * time.Second)
		e.EndedAt = &end
		e.Clip = api.Clip{Available: true, DurationS: assets.ClipDurationS, SizeBytes: int64(len(assets.Clip))}
	} else {
		e.EndedAt = &now
	}
	var thumb []byte
	camID := ""
	if cam != nil {
		id := cam.ID
		e.CameraID, camID = &id, id
		thumb = frameNow()
	}
	armed := cam != nil && rules.Armed(cam.ID, cam.Alerts, h.st.Mode, h.st.Modes, now, h.loc)
	var recipients []string
	for _, m := range h.st.Members {
		if rules.ShouldNotify(typ, e.Labels, camID, armed, h.prefsLocked(m.UID), h.st.Snoozes[m.UID], now, h.loc) {
			recipients = append(recipients, m.UID)
		}
	}
	thumbs := h.thumbs()
	if thumb != nil {
		thumbs[e.ID] = thumb
	}
	if len(recipients) > 0 && h.link != nil && len(h.st.HomeKeys) > 0 {
		// Members who chose critical alerts get theirs marked critical (section 7.3).
		var normal, critical []string
		for _, uid := range recipients {
			if h.prefsLocked(uid).Critical && rules.Critical(typ, h.st.Mode) {
				critical = append(critical, uid)
			} else {
				normal = append(normal, uid)
			}
		}
		for i, group := range [][]string{normal, critical} {
			if len(group) == 0 {
				continue
			}
			m := h.notifyMessageLocked(e, cam, thumb, group)
			if i == 1 {
				m.Data["critical"] = "1"
			}
			e.Alerted = h.link.send(m) || e.Alerted
		}
	}
	// No way to push (no internet): text instead, if the owner set that up (section 7.11).
	if len(recipients) > 0 && !e.Alerted && (h.sim.internetPath == "none" || !h.sim.relayConnected) {
		h.smsForEventLocked(e, cam)
	}
	h.st.Events = append(h.st.Events, e)
	if len(h.st.Events) > maxEvents {
		for _, old := range h.st.Events[:len(h.st.Events)-maxEvents] {
			delete(thumbs, old.ID)
		}
		h.st.Events = h.st.Events[len(h.st.Events)-maxEvents:]
	}
	h.saveLocked()
	h.broadcastLocked("event.created", map[string]any{"event": e})
	h.broadcastLocked("storage.updated", map[string]any{"storage": h.storageLocked()})
	return e
}

// PushContent is the decrypted `enc` of a push (section 7.3).
type PushContent struct {
	Type       string    `json:"type"`
	Labels     []string  `json:"labels,omitempty"`
	CameraID   *string   `json:"cameraId"`
	CameraName *string   `json:"cameraName"`
	StartedAt  time.Time `json:"startedAt"`
}

func (h *Hub) notifyMessageLocked(e *api.Event, cam *camRec, thumb []byte, recipients []string) api.Control {
	key := h.st.HomeKeys[0]
	content := PushContent{Type: e.Type, Labels: e.Labels, CameraID: e.CameraID, StartedAt: e.StartedAt}
	if cam != nil {
		n := cam.Name
		content.CameraName = &n
	}
	plain, _ := json.Marshal(content)
	aad := h.cfg.HubID + "|" + e.ID
	m := api.Control{
		Type: "notify", ID: api.RandomID("n_"), Recipients: recipients, Priority: "high", CollapseKey: e.ID,
		Data: map[string]string{
			"v": "1", "kind": "event", "hubId": h.cfg.HubID, "eventId": e.ID, "keyId": key.KeyID,
			"enc": base64.StdEncoding.EncodeToString(api.Seal(key.Key, plain, []byte(aad))),
		},
	}
	if thumb != nil {
		m.Blob = api.Seal(key.Key, thumb, []byte(aad+"|thumb"))
	}
	return m
}

// thumbs holds event thumbnails in memory (the mock does not persist images).
func (h *Hub) thumbs() map[string][]byte {
	if h.thumbStore == nil {
		h.thumbStore = map[string][]byte{}
	}
	return h.thumbStore
}

// eventGenerator raises motion (or person) events on a timer.
func (h *Hub) eventGenerator(ctx context.Context) {
	t := time.NewTicker(h.cfg.EventInterval)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
			h.mu.Lock()
			var online []*camRec
			for _, c := range h.st.Cameras {
				if c.Online && !c.Privacy {
					online = append(online, c)
				}
			}
			if h.st.Claimed && len(online) > 0 {
				typ := "motion"
				if h.cfg.Person && rand.IntN(2) == 0 {
					typ = "person"
				}
				// Movement somewhere in the picture: the camera's activity zones decide.
				cam := online[rand.IntN(len(online))]
				if rules.InActiveArea(cam.Alerts.Zones, rand.Float64(), rand.Float64()) {
					h.createLabelledEventLocked(typ, h.randomLabels(), cam, 0)
				}
			}
			h.mu.Unlock()
		}
	}
}

// ---- event endpoints ----

func (h *Hub) eventLocked(id string) (*api.Event, error) {
	for _, e := range h.st.Events {
		if e.ID == id {
			return e, nil
		}
	}
	return nil, api.NotFound()
}

func (h *Hub) listEvents(w http.ResponseWriter, r *http.Request) error {
	q := r.URL.Query()
	limit := 50
	if s := q.Get("limit"); s != "" {
		n, err := strconv.Atoi(s)
		if err != nil || n < 1 || n > 100 {
			return api.Validation("limit", "limit must be 1 to 100.")
		}
		limit = n
	}
	var from, to time.Time
	for _, f := range []struct {
		name string
		dst  *time.Time
	}{{"from", &from}, {"to", &to}} {
		if s := q.Get(f.name); s != "" {
			t, err := time.Parse(time.RFC3339, s)
			if err != nil {
				return api.Validation(f.name, f.name+" must be an RFC 3339 time.")
			}
			*f.dst = t
		}
	}
	var types []string
	if s := q.Get("type"); s != "" {
		types = strings.Split(s, ",")
	}
	var labels []string
	if s := q.Get("label"); s != "" {
		labels = strings.Split(s, ",")
	}
	cams := q["cameraId"]
	important := q.Get("important") == "true"
	var before int64 = 1 << 62
	if c := q.Get("cursor"); c != "" {
		n, err := strconv.ParseInt(c, 10, 64)
		if err != nil {
			return api.Validation("cursor", "Bad cursor.")
		}
		before = n
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	out := []api.Event{}
	var next *string
	for i := len(h.st.Events) - 1; i >= 0; i-- {
		e := h.st.Events[i]
		if e.Seq >= before {
			continue
		}
		if len(labels) > 0 && !slices.ContainsFunc(e.Labels, func(l string) bool { return slices.Contains(labels, l) }) ||
			len(types) > 0 && !slices.Contains(types, e.Type) ||
			len(cams) > 0 && (e.CameraID == nil || !slices.Contains(cams, *e.CameraID)) ||
			important && !e.Important ||
			!from.IsZero() && e.StartedAt.Before(from) ||
			!to.IsZero() && !e.StartedAt.Before(to) {
			continue
		}
		if len(out) == limit {
			c := strconv.FormatInt(out[len(out)-1].Seq, 10)
			next = &c
			break
		}
		out = append(out, *e)
	}
	api.WriteJSON(w, 200, api.Page[api.Event]{Items: out, NextCursor: next})
	return nil
}

func (h *Hub) getEvent(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	e, err := h.eventLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	api.WriteJSON(w, 200, e)
	return nil
}

func (h *Hub) patchEvent(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Important *bool `json:"important"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if body.Important == nil {
		return api.Validation("important", "important is required.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	e, err := h.eventLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	if *body.Important && !e.Important {
		s := h.storageLocked()
		if s.ImportantBytes+e.Clip.SizeBytes > s.ImportantLimitBytes {
			return api.Err(409, "IMPORTANT_LIMIT", "Too many clips are marked important.")
		}
	}
	e.Important = *body.Important
	h.importantChangedLocked(e)
	h.saveLocked()
	h.broadcastLocked("event.updated", map[string]any{"event": e})
	api.WriteJSON(w, 200, e)
	return nil
}

func (h *Hub) deleteEvent(w http.ResponseWriter, r *http.Request) error {
	id := r.PathValue("id")
	h.mu.Lock()
	defer h.mu.Unlock()
	gone, err := h.eventLocked(id)
	if err != nil {
		return err
	}
	if gone.BackedUp {
		h.dropBackupLocked(gone)
	}
	h.st.Events = slices.DeleteFunc(h.st.Events, func(e *api.Event) bool { return e.ID == id })
	delete(h.thumbs(), id)
	h.saveLocked()
	h.broadcastLocked("event.deleted", map[string]string{"id": id})
	h.broadcastLocked("storage.updated", map[string]any{"storage": h.storageLocked()})
	w.WriteHeader(204)
	return nil
}

func (h *Hub) eventThumb(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	e, err := h.eventLocked(r.PathValue("id"))
	var img []byte
	if err == nil {
		if !e.Thumbnail {
			err = api.NotFound()
		} else if img = h.thumbs()[e.ID]; img == nil {
			img = assets.Frames[int(e.Seq)%len(assets.Frames)] // after a restart
		}
	}
	h.mu.Unlock()
	if err != nil {
		return err
	}
	w.Header().Set("Content-Type", "image/jpeg")
	w.Header().Set("Cache-Control", "private, max-age=86400")
	_, _ = w.Write(img)
	return nil
}

func (h *Hub) eventClip(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	e, err := h.eventLocked(r.PathValue("id"))
	h.mu.Unlock()
	if err != nil {
		return err
	}
	if !e.Clip.Available {
		return api.NotFound()
	}
	w.Header().Set("Content-Type", "video/mp4")
	w.Header().Set("Cache-Control", "private, max-age=86400")
	if r.URL.Query().Get("download") == "1" {
		name := fmt.Sprintf("sconce-%s.mp4", e.StartedAt.In(h.loc).Format("2006-01-02-150405"))
		w.Header().Set("Content-Disposition", `attachment; filename="`+name+`"`)
	}
	http.ServeContent(w, r, "clip.mp4", e.StartedAt, bytes.NewReader(assets.Clip))
	return nil
}

func (h *Hub) record(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Seconds int `json:"seconds"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if body.Seconds < 5 || body.Seconds > 60 {
		return api.Validation("seconds", "seconds must be 5 to 60.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	if c.Privacy {
		return errPrivate()
	}
	if !c.Online {
		return api.Err(503, "CAMERA_OFFLINE", "The camera is not connected.")
	}
	e := h.createEventLocked("manual", c, body.Seconds)
	api.WriteJSON(w, 201, e)
	return nil
}
