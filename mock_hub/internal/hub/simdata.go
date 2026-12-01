package hub

import (
	"net/http"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// SIM data meter (section 7.9). The hub counts what goes over its SIM, by day and by use, and
// warns members (event sim_data_high) when the month's use crosses the warning level and again
// at the limit.

func (h *Hub) simRoutes(m *http.ServeMux) {
	m.HandleFunc("GET /api/v1/sim/usage", h.auth(api.RoleViewer, h.getSIMUsage))
	m.HandleFunc("PUT /api/v1/sim/usage-settings", h.auth(api.RoleAdmin, h.putSIMSettings))
}

// periodLocked is the current billing month: from resetDay this month (or last month).
func (h *Hub) periodLocked(now time.Time) (time.Time, time.Time) {
	day := h.st.SIMSettings.ResetDay
	if day < 1 || day > 28 {
		day = 1
	}
	n := now.In(h.loc)
	start := time.Date(n.Year(), n.Month(), day, 0, 0, 0, 0, h.loc)
	if n.Before(start) {
		start = start.AddDate(0, -1, 0)
	}
	return start, start.AddDate(0, 1, 0).Add(-time.Second)
}

func (h *Hub) simUsageLocked() api.SIMUsage {
	now := time.Now()
	start, end := h.periodLocked(now)
	s := h.st.SIMSettings
	u := api.SIMUsage{
		PeriodStart: start.Format("2006-01-02"), PeriodEnd: end.Format("2006-01-02"),
		UsedBytes: h.sim.simUsed, LimitBytes: s.LimitBytes, WarnPercent: s.WarnPercent, ResetDay: s.ResetDay,
		ByUse: map[string]int64{"live": h.sim.simUsed * 55 / 100, "alerts": h.sim.simUsed * 25 / 100, "control": h.sim.simUsed * 15 / 100},
	}
	u.ByUse["other"] = h.sim.simUsed - u.ByUse["live"] - u.ByUse["alerts"] - u.ByUse["control"]
	// Spread the month's use over the days so far, heavier on some days (looks like real use).
	days := int(now.In(h.loc).Sub(start).Hours()/24) + 1
	weights, total := make([]int64, days), int64(0)
	for i := range weights {
		weights[i] = int64(3 + (i*7)%5)
		total += weights[i]
	}
	var given int64
	for i := range days {
		b := h.sim.simUsed * weights[i] / total
		if i == days-1 {
			b = h.sim.simUsed - given
		}
		given += b
		u.Daily = append(u.Daily, api.DayBytes{Date: start.AddDate(0, 0, i).Format("2006-01-02"), Bytes: b})
	}
	return u
}

// addSIMBytesLocked counts data and raises sim_data_high at the warning level and at the limit.
func (h *Hub) addSIMBytesLocked(n int64) {
	before := h.sim.simUsed
	h.sim.simUsed += n
	limit := h.st.SIMSettings.LimitBytes
	if limit == nil || *limit <= 0 || !h.st.Claimed {
		return
	}
	warn := *limit * int64(h.st.SIMSettings.WarnPercent) / 100
	if (before < warn && h.sim.simUsed >= warn) || (before < *limit && h.sim.simUsed >= *limit) {
		h.createEventLocked("sim_data_high", nil, 0)
	}
}

func (h *Hub) getSIMUsage(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	api.WriteJSON(w, 200, h.simUsageLocked())
	return nil
}

func (h *Hub) putSIMSettings(w http.ResponseWriter, r *http.Request) error {
	var s api.SIMSettings
	if err := api.ReadJSON(r, &s); err != nil {
		return err
	}
	if s.LimitBytes != nil && *s.LimitBytes < 100_000_000 {
		return api.Validation("limitBytes", "A limit is at least 100 MB, or null for none.")
	}
	if s.WarnPercent < 50 || s.WarnPercent > 95 {
		return api.Validation("warnPercent", "Warn between 50 and 95 percent.")
	}
	if s.ResetDay < 1 || s.ResetDay > 28 {
		return api.Validation("resetDay", "The plan renews on a day from 1 to 28.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	h.st.SIMSettings = s
	h.logLocked("sim_settings_changed", principalOf(r).UID, "", nil)
	h.saveLocked()
	api.WriteJSON(w, 200, h.simUsageLocked())
	return nil
}
