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
