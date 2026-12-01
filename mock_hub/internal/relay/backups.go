package relay

import (
	"log"
	"net/http"
	"sort"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// Cloud backup of important clips (section 5.6). The relay keeps only a list per hub
// (event ID, size, key ID, times) and signs short-lived links for the object store.

const (
	backupLimitBytes = 1 << 30 // 1 GB per home
	putTTL           = 15 * time.Minute
	getTTL           = 5 * time.Minute
)

type BackupRec struct {
	ID        string    `json:"id"`
	EventID   string    `json:"eventId"`
	KeyID     string    `json:"keyId"`
	SizeBytes int64     `json:"sizeBytes"`
	StartedAt time.Time `json:"startedAt"`
	CreatedAt time.Time `json:"createdAt"`
	Done      bool      `json:"-"`
}

func objectKey(hubID, id string) string { return hubID + "/" + id }

func (r *Relay) backupsLocked(hubID string) []*BackupRec {
	if r.st.Backups == nil {
		r.st.Backups = map[string][]*BackupRec{}
	}
	return r.st.Backups[hubID]
}

func (r *Relay) usedLocked(hubID string) int64 {
	var n int64
	for _, b := range r.backupsLocked(hubID) {
		n += b.SizeBytes
	}
	return n
}

// handleBackup answers the hub's backup.* control messages.
func (r *Relay) handleBackup(c *hubConn, m api.Control) {
	r.mu.Lock()
	defer r.mu.Unlock()
	h := r.st.Hubs[c.id]
	if h == nil || h.Owner == "" {
		return
	}
	switch m.Type {
	case "backup.put":
		for _, b := range r.backupsLocked(h.ID) {
			if b.EventID == m.EventID { // already there (or under way): replace
				r.dropLocked(h.ID, b.ID)
				break
			}
		}
		if r.usedLocked(h.ID)+m.SizeBytes > backupLimitBytes {
			c.send(api.Control{Type: "backup.url", ID: m.ID, EventID: m.EventID, Error: "BACKUP_FULL"})
			return
		}
		b := &BackupRec{ID: api.RandomID("bk_"), EventID: m.EventID, KeyID: m.KeyID, SizeBytes: m.SizeBytes, StartedAt: time.Unix(m.TS, 0), CreatedAt: time.Now().Truncate(time.Second)}
		r.st.Backups[h.ID] = append(r.st.Backups[h.ID], b)
		r.saveLocked()
		c.send(api.Control{Type: "backup.url", ID: m.ID, EventID: m.EventID, URL: r.store.PresignPut(objectKey(h.ID, b.ID), putTTL)})
	case "backup.done":
		for _, b := range r.backupsLocked(h.ID) {
			if b.EventID == m.EventID {
				b.Done = true
			}
		}
		r.saveLocked()
	case "backup.delete":
		for _, b := range r.backupsLocked(h.ID) {
			if m.EventID == "" || b.EventID == m.EventID {
				r.dropLocked(h.ID, b.ID)
			}
		}
		r.saveLocked()
	}
}

// dropLocked deletes one backup, object included (real deletion).
func (r *Relay) dropLocked(hubID, id string) {
	list := r.st.Backups[hubID]
	for i, b := range list {
		if b.ID == id {
			r.st.Backups[hubID] = append(list[:i:i], list[i+1:]...)
			key := objectKey(hubID, id)
			go func() {
				if err := r.store.Delete(key); err != nil {
					log.Printf("relay: deleting backup %s: %v", key, err)
				}
			}()
			return
		}
	}
}

// dropAllLocked deletes every backup of a hub (released, or its owner deleted the account).
func (r *Relay) dropAllLocked(hubID string) {
	for _, b := range append([]*BackupRec(nil), r.backupsLocked(hubID)...) {
		r.dropLocked(hubID, b.ID)
	}
	delete(r.st.Backups, hubID)
}

func (r *Relay) listBackups(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, _, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	items := []*BackupRec{}
	for _, b := range r.backupsLocked(h.ID) {
		if b.Done {
			items = append(items, b)
		}
	}
	sort.Slice(items, func(i, j int) bool { return items[i].StartedAt.After(items[j].StartedAt) })
	api.WriteJSON(w, 200, map[string]any{"items": items, "usedBytes": r.usedLocked(h.ID), "limitBytes": backupLimitBytes})
	return nil
}

func (r *Relay) downloadBackup(w http.ResponseWriter, req *http.Request) error {
	p := principal(req)
	r.mu.Lock()
	defer r.mu.Unlock()
	h, _, err := r.hubAndRoleLocked(req.PathValue("hubId"), p.UID)
	if err != nil {
		return err
	}
	for _, b := range r.backupsLocked(h.ID) {
		if b.ID == req.PathValue("id") && b.Done {
			api.WriteJSON(w, 200, map[string]any{"url": r.store.PresignGet(objectKey(h.ID, b.ID), getTTL), "keyId": b.KeyID, "eventId": b.EventID})
			return nil
		}
	}
	return api.NotFound()
}

func (r *Relay) serveStore(w http.ResponseWriter, req *http.Request) error {
	if r.local == nil {
		return api.NotFound()
	}
	return r.local.serve(w, req)
}

// SetStoreBase points the stand-in store's links at base (tests start the relay before they
// know its address).
func (r *Relay) SetStoreBase(base string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.local != nil {
		r.local.base = strings.TrimRight(base, "/")
	}
}
