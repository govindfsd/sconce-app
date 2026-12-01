package rules

import (
	"encoding/json"
	"os"
	"testing"
	"time"

	"sconce.dev/mockhub/internal/api"
)

type fixtureCase struct {
	Now    time.Time `json:"now"`
	Mode   string    `json:"mode"`
	Modes  api.Modes `json:"modes"`
	Camera struct {
		ID     string     `json:"id"`
		Alerts api.Alerts `json:"alerts"`
	} `json:"camera"`
	Event struct {
		Type     string   `json:"type"`
		CameraID *string  `json:"cameraId"`
		Labels   []string `json:"labels"`
	} `json:"event"`
	User struct {
		Types      map[string]bool `json:"types"`
		Labels     map[string]bool `json:"labels"`
		QuietHours api.QuietHours  `json:"quietHours"`
		Snoozes    []api.Snooze    `json:"snoozes"`
	} `json:"user"`
}

// merge deep-merges override into base: objects merge, everything else replaces.
func merge(base, override any) any {
	b, ok1 := base.(map[string]any)
	o, ok2 := override.(map[string]any)
	if !ok1 || !ok2 {
		return override
	}
	out := map[string]any{}
	for k, v := range b {
		out[k] = v
	}
	for k, v := range o {
		if bv, ok := out[k]; ok {
			out[k] = merge(bv, v)
		} else {
			out[k] = v
		}
	}
	return out
}

func TestFixtures(t *testing.T) {
	raw, err := os.ReadFile("../../../contract/fixtures/rules_cases.json")
	if err != nil {
		t.Fatal(err)
	}
	var file struct {
		Timezone string         `json:"timezone"`
		Base     map[string]any `json:"base"`
		Cases    []struct {
			Name     string         `json:"name"`
			Override map[string]any `json:"override"`
			Expect   struct {
				Armed  bool `json:"armed"`
				Notify bool `json:"notify"`
			} `json:"expect"`
		} `json:"cases"`
	}
	if err := json.Unmarshal(raw, &file); err != nil {
		t.Fatal(err)
	}
	loc, err := time.LoadLocation(file.Timezone)
	if err != nil {
		t.Fatal(err)
	}
	if len(file.Cases) < 30 {
		t.Fatalf("expected the full fixture set, got %d cases", len(file.Cases))
	}
	for _, c := range file.Cases {
		t.Run(c.Name, func(t *testing.T) {
			merged, _ := json.Marshal(merge(file.Base, c.Override))
			var fc fixtureCase
			if err := json.Unmarshal(merged, &fc); err != nil {
				t.Fatal(err)
			}
			armed := Armed(fc.Camera.ID, fc.Camera.Alerts, fc.Mode, fc.Modes, fc.Now, loc)
			if armed != c.Expect.Armed {
				t.Errorf("armed = %v, want %v", armed, c.Expect.Armed)
			}
			cam := ""
			if fc.Event.CameraID != nil {
				cam = *fc.Event.CameraID
			}
			prefs := api.NotificationPrefs{Types: fc.User.Types, QuietHours: fc.User.QuietHours, Labels: fc.User.Labels}
			notify := ShouldNotify(fc.Event.Type, fc.Event.Labels, cam, armed, prefs, fc.User.Snoozes, fc.Now, loc)
			if notify != c.Expect.Notify {
				t.Errorf("notify = %v, want %v", notify, c.Expect.Notify)
			}
		})
	}
}

func TestParseClock(t *testing.T) {
	for in, want := range map[string]int{"00:00": 0, "06:30": 390, "24:00": 1440} {
		if got, err := ParseClock(in); err != nil || got != want {
			t.Errorf("ParseClock(%q) = %d, %v", in, got, err)
		}
	}
	for _, bad := range []string{"6:30", "25:00", "12:60", "24:01", "ab:cd", ""} {
		if _, err := ParseClock(bad); err == nil {
			t.Errorf("ParseClock(%q) should fail", bad)
		}
	}
}

func TestZoneFixtures(t *testing.T) {
	raw, err := os.ReadFile("../../../contract/fixtures/zone_cases.json")
	if err != nil {
		t.Fatal(err)
	}
	var f struct {
		Cases []struct {
			Name   string     `json:"name"`
			Zones  []api.Zone `json:"zones"`
			X, Y   float64
			Expect bool `json:"expect"`
		} `json:"cases"`
	}
	if err := json.Unmarshal(raw, &f); err != nil {
		t.Fatal(err)
	}
	for _, c := range f.Cases {
		if err := validateZones(c.Zones); err != nil {
			t.Errorf("%s: fixture zones invalid: %v", c.Name, err)
		}
		if got := InActiveArea(c.Zones, c.X, c.Y); got != c.Expect {
			t.Errorf("%s: got %v, want %v", c.Name, got, c.Expect)
		}
	}
}
