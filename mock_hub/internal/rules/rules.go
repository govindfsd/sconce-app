// Package rules implements the arming and notification rules of
// docs/api-contract.md section 9. Test vectors: contract/fixtures/rules_cases.json.
package rules

import (
	"fmt"
	"slices"
	"time"

	"sconce.dev/mockhub/internal/api"
)

var dayNames = []string{"sun", "mon", "tue", "wed", "thu", "fri", "sat"}

// AllDays lists every weekday, for quiet hours.
var AllDays = []string{"mon", "tue", "wed", "thu", "fri", "sat", "sun"}

// ParseClock parses "HH:MM" into minutes after midnight. "24:00" is allowed.
func ParseClock(s string) (int, error) {
	var h, m int
	if _, err := fmt.Sscanf(s, "%d:%d", &h, &m); err != nil || len(s) != 5 {
		return 0, fmt.Errorf("time %q must be HH:MM", s)
	}
	if h < 0 || h > 24 || m < 0 || m > 59 || (h == 24 && m != 0) {
		return 0, fmt.Errorf("time %q is out of range", s)
	}
	return h*60 + m, nil
}

// ValidDay reports whether d is a day name used by schedules.
func ValidDay(d string) bool { return slices.Contains(dayNames, d) }

// WindowContains reports whether local time t (already in the hub time zone) is in w.
// A window whose end is not after its start runs past midnight and belongs to its start day.
func WindowContains(w api.Window, t time.Time) bool {
	start, err1 := ParseClock(w.Start)
	end, err2 := ParseClock(w.End)
	if err1 != nil || err2 != nil {
		return false
	}
	tod := t.Hour()*60 + t.Minute()
	today := dayNames[t.Weekday()]
	yesterday := dayNames[(t.Weekday()+6)%7]
	if end > start {
		return slices.Contains(w.Days, today) && tod >= start && tod < end
	}
	return (slices.Contains(w.Days, today) && tod >= start) ||
		(slices.Contains(w.Days, yesterday) && tod < end)
}

// Armed reports whether security alerts can fire for the camera at t.
func Armed(cameraID string, alerts api.Alerts, mode string, modes api.Modes, t time.Time, loc *time.Location) bool {
	if !alerts.Enabled {
		return false
	}
	list := modes.Get(mode)
	if list == nil || !slices.Contains(list.CameraIDs, cameraID) {
		return false
	}
	if !alerts.Schedule.Enabled {
		return true
	}
	local := t.In(loc)
	for _, w := range alerts.Schedule.Windows {
		if WindowContains(w, local) {
			return true
		}
	}
	return false
}

// LabelsWanted: movement the hub recognised alerts when any of its labels is wanted.
// A label missing from the member's choices counts as wanted.
func LabelsWanted(labels []string, want map[string]bool) bool {
	for _, l := range labels {
		if v, ok := want[l]; !ok || v {
			return true
		}
	}
	return false
}

// Critical reports whether an alert may break through silent mode for members who chose that:
// security events while the home is in Away or Night.
func Critical(evType, mode string) bool {
	return slices.Contains(SecurityTypes, evType) && (mode == "away" || mode == "night")
}

// SecurityTypes need the camera to be armed.
var SecurityTypes = []string{"motion", "person", "tamper"}

// QuietTypes are muted during quiet hours.
var QuietTypes = []string{"motion", "person", "storage_low", "camera_battery_low", "sim_data_high"}

// ShouldNotify reports whether a member with prefs and snoozes is told about an event
// of evType from cameraID (empty for hub events) at t. armed is armed(camera, t).
func ShouldNotify(evType string, labels []string, cameraID string, armed bool, prefs api.NotificationPrefs, snoozes []api.Snooze, t time.Time, loc *time.Location) bool {
	if evType == "manual" || !prefs.Types[evType] {
		return false
	}
	if len(labels) > 0 && !LabelsWanted(labels, prefs.Labels) {
		return false
	}
	if slices.Contains(SecurityTypes, evType) && !armed {
		return false
	}
	if cameraID != "" {
		for _, s := range snoozes {
			if s.CameraID == cameraID && s.SnoozedUntil.After(t) {
				return false
			}
		}
	}
	if prefs.QuietHours.Enabled && slices.Contains(QuietTypes, evType) {
		w := api.Window{Days: AllDays, Start: prefs.QuietHours.Start, End: prefs.QuietHours.End}
		if WindowContains(w, t.In(loc)) {
			return false
		}
	}
	return true
}

// ValidateAlerts checks alert settings from the app.
// MaxZones and the point limits keep zones cheap for the hub to test every frame.
const MaxZones = 4

// InActiveArea reports whether movement centred at (x, y) (fractions of the picture) may alert:
// never inside an "ignore" zone; and when the camera has "alert" zones, only inside one.
func InActiveArea(zones []api.Zone, x, y float64) bool {
	hasAlert, inAlert := false, false
	for _, z := range zones {
		in := inPolygon(z.Points, x, y)
		if z.Kind == "ignore" && in {
			return false
		}
		if z.Kind == "alert" {
			hasAlert = true
			inAlert = inAlert || in
		}
	}
	return !hasAlert || inAlert
}

// inPolygon is the even-odd ray test.
func inPolygon(p [][2]float64, x, y float64) bool {
	in := false
	for i, j := 0, len(p)-1; i < len(p); j, i = i, i+1 {
		xi, yi, xj, yj := p[i][0], p[i][1], p[j][0], p[j][1]
		if (yi > y) != (yj > y) && x < (xj-xi)*(y-yi)/(yj-yi)+xi {
			in = !in
		}
	}
	return in
}

func validateZones(zones []api.Zone) error {
	if len(zones) > MaxZones {
		return api.Validation("zones", fmt.Sprintf("At most %d zones.", MaxZones))
	}
	ids := map[string]bool{}
	for _, z := range zones {
		if z.ID == "" || ids[z.ID] {
			return api.Validation("zones.id", "Each zone needs its own id.")
		}
		ids[z.ID] = true
		if z.Kind != "alert" && z.Kind != "ignore" {
			return api.Validation("zones.kind", "Kind must be alert or ignore.")
		}
		if len([]rune(z.Name)) > 30 {
			return api.Validation("zones.name", "Name at most 30 characters.")
		}
		if len(z.Points) < 3 || len(z.Points) > 12 {
			return api.Validation("zones.points", "A zone has 3 to 12 points.")
		}
		for _, pt := range z.Points {
			if pt[0] < 0 || pt[0] > 1 || pt[1] < 0 || pt[1] > 1 {
				return api.Validation("zones.points", "Points are fractions of the picture, 0 to 1.")
			}
		}
	}
	return nil
}

func ValidateAlerts(a api.Alerts) error {
	if err := validateZones(a.Zones); err != nil {
		return err
	}
	if !slices.Contains([]string{"low", "medium", "high"}, a.Sensitivity) {
		return api.Validation("sensitivity", "Sensitivity must be low, medium or high.")
	}
	if len(a.Schedule.Windows) > 14 {
		return api.Validation("schedule.windows", "At most 14 windows.")
	}
	for _, w := range a.Schedule.Windows {
		if len(w.Days) == 0 {
			return api.Validation("schedule.windows.days", "Each window needs at least one day.")
		}
		for _, d := range w.Days {
			if !ValidDay(d) {
				return api.Validation("schedule.windows.days", "Unknown day "+d+".")
			}
		}
		if _, err := ParseClock(w.Start); err != nil {
			return api.Validation("schedule.windows.start", err.Error())
		}
		if _, err := ParseClock(w.End); err != nil {
			return api.Validation("schedule.windows.end", err.Error())
		}
	}
	return nil
}
