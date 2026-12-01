package hub

import (
	"fmt"
	"net/http"
	"regexp"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// SMS fallback (section 7.11). When an alert cannot go out as a push (no internet, but the SIM
// has signal), the hub texts the numbers the owner chose, from its own SIM. Capped so a fault
// cannot run up a bill: 10 texts a day per hub and one per event type per hour.

const (
	smsDailyCap   = 10
	smsPerTypeGap = time.Hour
	smsMaxNumbers = 3
)

var phoneRE = regexp.MustCompile(`^\+[1-9][0-9]{7,14}$`)

func (h *Hub) smsRoutes(m *http.ServeMux) {
	m.HandleFunc("GET /api/v1/sms", h.auth(api.RoleAdmin, h.getSMS))
	m.HandleFunc("PUT /api/v1/sms", h.auth(api.RoleOwner, h.putSMS))
	m.HandleFunc("POST /api/v1/sms/test", h.auth(api.RoleOwner, h.testSMS))
}

func (h *Hub) smsViewLocked() api.SMSSettings {
	s := h.st.SMS
	if s.Numbers == nil {
		s.Numbers = []api.SMSNumber{}
	}
	s.DailyCap = smsDailyCap
	s.SentToday = h.smsSentTodayLocked()
	return s
}

func (h *Hub) smsSentTodayLocked() int {
	today := time.Now().In(h.loc).Format("2006-01-02")
	n := 0
	for _, x := range h.st.SMSLog {
		if x.At.In(h.loc).Format("2006-01-02") == today {
			n++
		}
	}
	return n
}

// sendSMSLocked "sends" a text to every number, within the caps. Returns how many went.
func (h *Hub) sendSMSLocked(kind, text string) int {
	if h.sim.simSignal == 0 {
		return 0
	}
	now := time.Now()
	if kind != "test" {
		for _, x := range h.st.SMSLog {
			if x.Kind == kind && now.Sub(x.At) < smsPerTypeGap {
				return 0
			}
		}
	}
	sent := 0
	for _, n := range h.st.SMS.Numbers {
		if h.smsSentTodayLocked() >= smsDailyCap {
			break
		}
		h.st.SMSLog = append(h.st.SMSLog, api.SMSRecord{At: now, Kind: kind, To: n.Phone, Text: text})
		sent++
	}
	// Keep two days of records: enough for the caps and for the debug page.
	cut := now.Add(-48 * time.Hour)
	keep := h.st.SMSLog[:0]
	for _, x := range h.st.SMSLog {
		if x.At.After(cut) {
			keep = append(keep, x)
		}
	}
	h.st.SMSLog = keep
	h.saveLocked()
	return sent
}

// smsForEventLocked texts an alert that could not be pushed. Plain words, no links: an SMS is
// not encrypted, so it says only which camera, what and when.
func (h *Hub) smsForEventLocked(e *api.Event, cam *camRec) {
	if !h.st.SMS.Enabled || len(h.st.SMS.Numbers) == 0 {
		return
	}
	what := map[string]string{
		"motion": "movement", "person": "a person", "tamper": "camera moved or covered",
		"camera_offline": "camera offline", "hub_on_battery": "power cut, hub on backup battery",
		"hub_internet_lost": "home internet down", "camera_battery_low": "camera battery low",
		"storage_low": "storage problem",
	}[e.Type]
	if what == "" {
		return
	}
	where := ""
	if cam != nil {
		where = " at " + cam.Name
	}
	text := fmt.Sprintf("Sconce %s: %s%s, %s. Open the app when you can.", h.st.Name, what, where, e.StartedAt.In(h.loc).Format("3:04 PM"))
	h.sendSMSLocked(e.Type, strings.TrimSpace(text))
}

func (h *Hub) getSMS(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.smsViewLocked())
	return nil
}

func (h *Hub) putSMS(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Enabled bool            `json:"enabled"`
		Numbers []api.SMSNumber `json:"numbers"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if len(body.Numbers) > smsMaxNumbers {
		return api.Validation("numbers", "At most 3 numbers.")
	}
	for _, n := range body.Numbers {
		if !phoneRE.MatchString(n.Phone) {
			return api.Validation("numbers.phone", "Phone numbers in international form, like +919876543210.")
		}
		if len([]rune(n.Name)) > 40 {
			return api.Validation("numbers.name", "Name at most 40 characters.")
		}
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	h.st.SMS.Enabled, h.st.SMS.Numbers = body.Enabled, body.Numbers
	h.logLocked("sms_changed", principalOf(r).UID, "", nil)
	h.saveLocked()
	api.WriteJSON(w, 200, h.smsViewLocked())
	return nil
}

func (h *Hub) testSMS(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	if len(h.st.SMS.Numbers) == 0 {
		return api.Validation("numbers", "Add a number first.")
	}
	if h.sim.simSignal == 0 {
		return api.Err(503, "NO_SIM_SIGNAL", "The hub's SIM has no signal.")
	}
	if h.smsSentTodayLocked() >= smsDailyCap {
		return api.Err(429, "SMS_LIMIT", "The hub already sent 10 texts today.")
	}
	sent := h.sendSMSLocked("test", fmt.Sprintf("Sconce %s: this is a test. Your hub will text this number if it cannot reach the internet.", h.st.Name))
	h.logLocked("sms_test", principalOf(r).UID, "", nil)
	api.WriteJSON(w, 202, map[string]any{"sent": sent, "sms": h.smsViewLocked()})
	return nil
}
