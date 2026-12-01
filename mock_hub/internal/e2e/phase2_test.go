package e2e

import (
	"net/http"
	"testing"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// Privacy mode: off means no video, snapshots, recording or alerts, and anyone watching is cut off.
func TestPrivacyMode(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	ws := e.openWS(t, local, "wss://"+e.hubAddr+"/api/v1/ws", tok)
	var ls api.LiveSession
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/live"), tok, api.LiveRequest{Transport: "mjpeg"}), 201).json(t, &ls)

	var c api.Camera
	must(t, do(t, local, "PATCH", e.localURL("/api/v1/cameras/"+camID), tok, map[string]any{"privacy": true}), 200).json(t, &c)
	if !c.Privacy || c.Armed {
		t.Fatalf("after privacy on: privacy=%v armed=%v", c.Privacy, c.Armed)
	}
	ws.untilWithin(t, 5*time.Second, func(m api.Message) bool {
		var d struct{ SessionID, Reason string }
		remarshal(m.Data, &d)
		return m.Type == "live.ended" && d.SessionID == ls.SessionID && d.Reason == "privacy"
	})
	for _, r := range []resp{
		do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/live"), tok, api.LiveRequest{Transport: "mjpeg"}),
		do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID+"/snapshot"), tok, nil),
		do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/record"), tok, map[string]int{"seconds": 10}),
		do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]string{"type": "motion", "cameraId": camID}),
	} {
		if r.status != 409 || r.code() != "CAMERA_PRIVATE" {
			t.Fatalf("while private: %d %s", r.status, r.code())
		}
	}
	// Health still reports: the person should know if the camera is unwell.
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]string{"type": "camera_battery_low", "cameraId": camID}), 201)

	must(t, do(t, local, "PATCH", e.localURL("/api/v1/cameras/"+camID), tok, map[string]any{"privacy": false}), 200).json(t, &c)
	if c.Privacy {
		t.Fatal("privacy still on")
	}
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID+"/snapshot"), tok, nil), 200)
}

// Activity zones: movement outside them makes no event; ignore zones win.
func TestActivityZones(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	var a api.Alerts
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID+"/alerts"), tok, nil), 200).json(t, &a)
	a.Zones = []api.Zone{
		{ID: "z1", Name: "Gate", Kind: "alert", Points: [][2]float64{{0, 0}, {0.5, 0}, {0.5, 1}, {0, 1}}},
		{ID: "z2", Name: "Plant", Kind: "ignore", Points: [][2]float64{{0, 0}, {0.2, 0}, {0.2, 0.2}, {0, 0.2}}},
	}
	must(t, do(t, local, "PUT", e.localURL("/api/v1/cameras/"+camID+"/alerts"), tok, a), 200)

	raise := func(x, y float64) resp {
		return do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]any{"type": "motion", "cameraId": camID, "at": []float64{x, y}})
	}
	must(t, raise(0.3, 0.5), 201) // in the gate zone
	must(t, raise(0.8, 0.5), 200) // outside every alert zone: ignored
	must(t, raise(0.1, 0.1), 200) // in the plant: ignored
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]any{"type": "camera_battery_low", "cameraId": camID, "at": []float64{0.9, 0.9}}), 201)

	bad := a
	bad.Zones = []api.Zone{{ID: "z1", Kind: "alert", Points: [][2]float64{{0, 0}, {1.5, 0}, {0, 1}}}}
	if r := do(t, local, "PUT", e.localURL("/api/v1/cameras/"+camID+"/alerts"), tok, bad); r.status != 400 {
		t.Fatalf("point outside the picture accepted: %d", r.status)
	}
	var back api.Alerts
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID+"/alerts"), tok, nil), 200).json(t, &back)
	if len(back.Zones) != 2 || back.Zones[1].Kind != "ignore" {
		t.Fatalf("zones not kept: %+v", back.Zones)
	}
}
