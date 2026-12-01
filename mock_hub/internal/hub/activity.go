package hub

import (
	"net/http"
	"strconv"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// The activity log (section 7.8): who watched, who changed what, new phones. Kept on the hub,
// with member IDs only; the app shows names from the relay's member list.

const (
	activityKeep    = 2000
	activityMaxDays = 90
)

// logLocked adds an entry. Caller holds h.mu.
func (h *Hub) logLocked(kind, uid, cameraID string, detail map[string]string) {
	a := api.Activity{ID: api.RandomID("act_"), At: time.Now().Truncate(time.Second), Kind: kind, UID: uid, Detail: detail}
	if cameraID != "" {
		a.CameraID = &cameraID
	}
	cut := time.Now().Add(-activityMaxDays * 24 * time.Hour)
	keep := []api.Activity{a}
	for _, x := range h.st.Activity {
		if len(keep) >= activityKeep || x.At.Before(cut) {
			break
		}
		keep = append(keep, x)
	}
	h.st.Activity = keep
	h.saveLocked()
}

// seenPhoneLocked records the first request from a phone (session ID) for a member.
func (h *Hub) seenPhoneLocked(uid, sid string) {
	if sid == "" {
		return
	}
	if h.st.KnownPhones == nil {
		h.st.KnownPhones = map[string][]string{}
	}
	for _, s := range h.st.KnownPhones[uid] {
		if s == sid {
			return
		}
	}
	h.st.KnownPhones[uid] = append(h.st.KnownPhones[uid], sid)
	h.logLocked("new_phone", uid, "", nil)
}

// membersChangedLocked logs who joined, left or got a new role.
func (h *Hub) membersChangedLocked(before, after []api.Member) {
	old := map[string]string{}
	for _, m := range before {
		old[m.UID] = m.Role
	}
	now := map[string]bool{}
	for _, m := range after {
		now[m.UID] = true
		switch role, ok := old[m.UID]; {
		case !ok:
			h.logLocked("member_joined", m.UID, "", map[string]string{"role": m.Role})
		case role != m.Role:
			h.logLocked("member_role", m.UID, "", map[string]string{"role": m.Role})
		}
	}
	for _, m := range before {
		if !now[m.UID] {
			h.logLocked("member_left", m.UID, "", nil)
		}
	}
}

func (h *Hub) getActivity(w http.ResponseWriter, r *http.Request) error {
	limit := 50
	if v, err := strconv.Atoi(r.URL.Query().Get("limit")); err == nil && v > 0 && v <= 200 {
		limit = v
	}
	before := r.URL.Query().Get("before")
	h.mu.Lock()
	defer h.mu.Unlock()
	items := []api.Activity{}
	started := before == ""
	var next *string
	for _, a := range h.st.Activity {
		if !started {
			started = a.ID == before
			continue
		}
		if len(items) == limit {
			id := items[len(items)-1].ID
			next = &id
			break
		}
		items = append(items, a)
	}
	api.WriteJSON(w, 200, map[string]any{"items": items, "nextBefore": next})
	return nil
}
