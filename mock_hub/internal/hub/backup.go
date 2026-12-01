package hub

import (
	"bytes"
	"net/http"
	"time"

	"sconce.dev/mockhub/internal/api"
	"sconce.dev/mockhub/internal/assets"
)

// Cloud backup of important clips (section 7.13). Off by default; the owner turns it on. The
// hub seals each clip with the home key before it leaves the house, asks the relay for a
// short-lived upload link and uploads it there directly. Un-marking or deleting the clip, or
// turning backup off, deletes the copy.

func (h *Hub) backupRoutes(m *http.ServeMux) {
	m.HandleFunc("GET /api/v1/backup", h.auth(api.RoleViewer, h.getBackup))
	m.HandleFunc("PUT /api/v1/backup", h.auth(api.RoleOwner, h.putBackup))
}

func (h *Hub) backupViewLocked() api.BackupSettings {
	v := api.BackupSettings{Enabled: h.st.Backup.Enabled, Full: h.st.Backup.Full, LimitBytes: 1 << 30}
	for _, e := range h.st.Events {
		if e.BackedUp {
			v.Clips++
			v.UsedBytes += e.Clip.SizeBytes
		}
	}
	return v
}

func (h *Hub) getBackup(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.backupViewLocked())
	return nil
}

func (h *Hub) putBackup(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Enabled bool `json:"enabled"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	was := h.st.Backup.Enabled
	h.st.Backup.Enabled = body.Enabled
	h.st.Backup.Full = false
	switch {
	case body.Enabled && !was:
		for _, e := range h.st.Events {
			if e.Important && e.Clip.Available && !e.BackedUp {
				h.startBackupLocked(e)
			}
		}
	case !body.Enabled && was:
		// Off means the copies go: delete every one.
		if h.link != nil {
			h.link.send(api.Control{Type: "backup.delete"})
		}
		h.pendingBackups = nil // uploads under way are dropped when they finish
		for _, e := range h.st.Events {
			if e.BackedUp {
				e.BackedUp = false
				h.broadcastLocked("event.updated", map[string]any{"event": e})
			}
		}
	}
	h.logLocked("backup_changed", principalOf(r).UID, "", map[string]string{"enabled": map[bool]string{true: "true", false: "false"}[body.Enabled]})
	h.saveLocked()
	api.WriteJSON(w, 200, h.backupViewLocked())
	return nil
}

// importantChangedLocked follows marking and un-marking a clip important.
func (h *Hub) importantChangedLocked(e *api.Event) {
	if !h.st.Backup.Enabled {
		return
	}
	if e.Important && e.Clip.Available && !e.BackedUp {
		h.startBackupLocked(e)
	} else if !e.Important {
		h.dropBackupLocked(e)
	}
}

// dropBackupLocked deletes the copy, also one still being uploaded (the relay already holds a
// record for it from backup.put).
func (h *Hub) dropBackupLocked(e *api.Event) {
	_, pending := h.pendingBackups[e.ID]
	if !e.BackedUp && !pending && !h.uploading[e.ID] {
		return
	}
	delete(h.pendingBackups, e.ID)
	if h.link != nil {
		h.link.send(api.Control{Type: "backup.delete", EventID: e.ID})
	}
	e.BackedUp = false
}

// startBackupLocked seals the clip and asks the relay where to put it.
func (h *Hub) startBackupLocked(e *api.Event) {
	if h.link == nil || len(h.st.HomeKeys) == 0 {
		return
	}
	k := h.st.HomeKeys[0]
	sealed := api.Seal(k.Key, assets.Clip, []byte(h.cfg.HubID+"|"+e.ID+"|clip"))
	if h.pendingBackups == nil {
		h.pendingBackups = map[string][]byte{}
	}
	h.pendingBackups[e.ID] = sealed
	h.link.send(api.Control{Type: "backup.put", ID: api.RandomID("req_"), EventID: e.ID, KeyID: k.KeyID, SizeBytes: int64(len(sealed)), TS: e.StartedAt.Unix()})
}

// backupURL: the relay answered with an upload link (or BACKUP_FULL).
func (h *Hub) backupURL(m api.Control) {
	h.mu.Lock()
	sealed := h.pendingBackups[m.EventID]
	delete(h.pendingBackups, m.EventID)
	if m.Error != "" {
		h.st.Backup.Full = m.Error == "BACKUP_FULL"
		h.saveLocked()
	}
	if m.URL != "" && (sealed == nil || !h.st.Backup.Enabled) {
		// Un-marked, deleted or backup turned off meanwhile: the relay's record must go too.
		if h.link != nil {
			h.link.send(api.Control{Type: "backup.delete", EventID: m.EventID})
		}
		sealed = nil
	}
	if sealed != nil {
		if h.uploading == nil {
			h.uploading = map[string]bool{}
		}
		h.uploading[m.EventID] = true
	}
	h.mu.Unlock()
	if sealed == nil || m.URL == "" {
		return
	}
	go func() {
		ok := false
		defer func() {
			h.mu.Lock()
			defer h.mu.Unlock()
			delete(h.uploading, m.EventID)
			e, err := h.eventLocked(m.EventID)
			if ok && err == nil && e.Important && h.st.Backup.Enabled {
				e.BackedUp = true
				h.saveLocked()
				h.broadcastLocked("event.updated", map[string]any{"event": e})
				h.link.send(api.Control{Type: "backup.done", EventID: e.ID})
				return
			}
			// Failed, or no longer wanted: nothing must stay behind in the cloud.
			h.link.send(api.Control{Type: "backup.delete", EventID: m.EventID})
		}()
		req, _ := http.NewRequest("PUT", m.URL, bytes.NewReader(sealed))
		req.ContentLength = int64(len(sealed))
		c := &http.Client{Timeout: 2 * time.Minute}
		res, err := c.Do(req)
		if err != nil {
			return
		}
		res.Body.Close()
		ok = res.StatusCode < 300
	}()
}
