package e2e

import (
	"bytes"
	"encoding/json"
	"io"
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/pion/webrtc/v4"

	"sconce.dev/mockhub/internal/api"
	"sconce.dev/mockhub/internal/hub"
	"sconce.dev/mockhub/internal/relay"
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

// audioOffer makes a WebRTC offer with video to receive and audio both ways.
func audioOffer(t *testing.T) (*webrtc.PeerConnection, string) {
	pc, err := webrtc.NewPeerConnection(webrtc.Configuration{})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = pc.Close() })
	if _, err := pc.AddTransceiverFromKind(webrtc.RTPCodecTypeVideo, webrtc.RTPTransceiverInit{Direction: webrtc.RTPTransceiverDirectionRecvonly}); err != nil {
		t.Fatal(err)
	}
	mic, _ := webrtc.NewTrackLocalStaticSample(webrtc.RTPCodecCapability{MimeType: webrtc.MimeTypeOpus}, "audio", "phone")
	if _, err := pc.AddTrack(mic); err != nil {
		t.Fatal(err)
	}
	offer, _ := pc.CreateOffer(nil)
	gathered := webrtc.GatheringCompletePromise(pc)
	_ = pc.SetLocalDescription(offer)
	<-gathered
	return pc, pc.LocalDescription().SDP
}

// Two-way talk: audio in the answer, one person talks at a time, the turn ends with the session.
func TestTalkSirenMessages(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()

	start := func() api.LiveSession {
		pc, offer := audioOffer(t)
		var ls api.LiveSession
		must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/live"), tok,
			api.LiveRequest{Transport: "webrtc", SDPOffer: offer, Audio: true}), 201).json(t, &ls)
		if ls.SDPAnswer == nil || !strings.Contains(*ls.SDPAnswer, "m=audio") || !strings.Contains(*ls.SDPAnswer, "opus") {
			t.Fatal("answer has no audio")
		}
		_ = pc.SetRemoteDescription(webrtc.SessionDescription{Type: webrtc.SDPTypeAnswer, SDP: *ls.SDPAnswer})
		return ls
	}
	a, b := start(), start()
	talk := func(s api.LiveSession, on bool) resp {
		return do(t, local, "POST", e.localURL("/api/v1/live/"+s.SessionID+"/talk"), tok, map[string]bool{"on": on})
	}
	must(t, talk(a, true), 204)
	if r := talk(b, true); r.status != 409 || r.code() != "TALK_BUSY" {
		t.Fatalf("second talker: %d %s", r.status, r.code())
	}
	var c api.Camera
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID), tok, nil), 200).json(t, &c)
	if !c.Talking {
		t.Fatal("camera does not show someone talking")
	}
	// Ending a's session gives the turn back.
	must(t, do(t, local, "DELETE", e.localURL("/api/v1/live/"+a.SessionID), tok, nil), 204)
	must(t, talk(b, true), 204)
	must(t, talk(b, false), 204)
	must(t, do(t, local, "DELETE", e.localURL("/api/v1/live/"+b.SessionID), tok, nil), 204)

	// Siren: plays, shows on the camera, stops.
	var played struct{ Playing api.Sound }
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/sound"), tok, map[string]any{"sound": "siren", "seconds": 10}), 202).json(t, &played)
	if played.Playing.Sound != "siren" || time.Until(played.Playing.Until) < 8*time.Second {
		t.Fatalf("siren: %+v", played.Playing)
	}
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID), tok, nil), 200).json(t, &c)
	if c.Sound == nil {
		t.Fatal("camera does not show the siren")
	}
	must(t, do(t, local, "DELETE", e.localURL("/api/v1/cameras/"+camID+"/sound"), tok, nil), 204)
	must(t, do(t, local, "GET", e.localURL("/api/v1/cameras/"+camID), tok, nil), 200).json(t, &c)
	if c.Sound != nil {
		t.Fatal("siren still playing after stop")
	}

	// A recorded message: upload, list, play on the camera, fetch, delete.
	req, _ := http.NewRequest("POST", e.localURL("/api/v1/messages?name=Please+wait&durationS=4.5"), strings.NewReader("fake-aac-bytes"))
	req.Header.Set("Authorization", "Bearer "+tok)
	req.Header.Set("Content-Type", "audio/mp4")
	res, err := local.Do(req)
	if err != nil || res.StatusCode != 201 {
		t.Fatalf("upload: %v %v", err, res)
	}
	var m api.SpokenMessage
	_ = json.NewDecoder(res.Body).Decode(&m)
	res.Body.Close()
	var list struct{ Items []api.SpokenMessage }
	must(t, do(t, local, "GET", e.localURL("/api/v1/messages"), tok, nil), 200).json(t, &list)
	if len(list.Items) != 1 || list.Items[0].Name != "Please wait" {
		t.Fatalf("messages: %+v", list.Items)
	}
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/sound"), tok, map[string]any{"sound": "message", "messageId": m.ID}), 202)
	if r := must(t, do(t, local, "GET", e.localURL("/api/v1/messages/"+m.ID+"/audio"), tok, nil), 200); string(r.body) != "fake-aac-bytes" {
		t.Fatal("audio not returned")
	}
	must(t, do(t, local, "DELETE", e.localURL("/api/v1/messages/"+m.ID), tok, nil), 204)

	// Off for privacy: no sound either.
	must(t, do(t, local, "PATCH", e.localURL("/api/v1/cameras/"+camID), tok, map[string]any{"privacy": true}), 200)
	if r := do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/sound"), tok, map[string]any{"sound": "siren"}); r.code() != "CAMERA_PRIVATE" {
		t.Fatalf("siren while private: %d %s", r.status, r.code())
	}
}

// Activity log: newest first, member IDs only, pages with nextBefore.
func TestActivityLog(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	must(t, do(t, local, "POST", e.localURL("/api/v1/cameras/"+camID+"/live"), tok, api.LiveRequest{Transport: "mjpeg"}), 201)
	must(t, do(t, local, "PATCH", e.localURL("/api/v1/cameras/"+camID), tok, map[string]any{"privacy": true}), 200)
	must(t, do(t, local, "PUT", e.localURL("/api/v1/mode"), tok, map[string]string{"mode": "home"}), 200)

	var page struct {
		Items      []api.Activity
		NextBefore *string
	}
	must(t, do(t, local, "GET", e.localURL("/api/v1/activity"), tok, nil), 200).json(t, &page)
	var kinds []string
	for _, a := range page.Items {
		kinds = append(kinds, a.Kind)
		if a.UID == "" {
			t.Fatalf("entry without a member: %+v", a)
		}
	}
	want := []string{"mode_changed", "privacy_on", "live_viewed"}
	if len(kinds) < 4 || strings.Join(kinds[:3], ",") != strings.Join(want, ",") || kinds[len(kinds)-1] != "new_phone" {
		t.Fatalf("kinds = %v", kinds)
	}
	must(t, do(t, local, "GET", e.localURL("/api/v1/activity?limit=2"), tok, nil), 200).json(t, &page)
	if len(page.Items) != 2 || page.NextBefore == nil {
		t.Fatalf("first page: %+v", page)
	}
	var rest struct{ Items []api.Activity }
	must(t, do(t, local, "GET", e.localURL("/api/v1/activity?before="+*page.NextBefore), tok, nil), 200).json(t, &rest)
	if len(rest.Items) == 0 || rest.Items[0].Kind != "live_viewed" {
		t.Fatalf("second page: %+v", rest.Items)
	}
}

// SIM data meter: settings validated; crossing the warning level and the limit raises sim_data_high.
func TestSIMData(t *testing.T) {
	e, tok, _ := setupClaimed(t)
	local := e.localClient()
	var u api.SIMUsage
	must(t, do(t, local, "GET", e.localURL("/api/v1/sim/usage"), tok, nil), 200).json(t, &u)
	if u.LimitBytes != nil || u.WarnPercent != 80 || len(u.Daily) == 0 {
		t.Fatalf("defaults: %+v", u)
	}
	var sum int64
	for _, d := range u.Daily {
		sum += d.Bytes
	}
	if sum != u.UsedBytes {
		t.Fatalf("days add up to %d, used %d", sum, u.UsedBytes)
	}
	if r := do(t, local, "PUT", e.localURL("/api/v1/sim/usage-settings"), tok, map[string]any{"limitBytes": 1000, "warnPercent": 80, "resetDay": 1}); r.status != 400 {
		t.Fatalf("tiny limit accepted: %d", r.status)
	}
	limit := u.UsedBytes + 1_000_000_000
	must(t, do(t, local, "PUT", e.localURL("/api/v1/sim/usage-settings"), tok, map[string]any{"limitBytes": limit, "warnPercent": 80, "resetDay": 5}), 200).json(t, &u)
	if u.ResetDay != 5 || *u.LimitBytes != limit {
		t.Fatalf("settings not kept: %+v", u)
	}
	count := func() int {
		var ev struct{ Items []api.Event }
		must(t, do(t, local, "GET", e.localURL("/api/v1/events?type=sim_data_high"), tok, nil), 200).json(t, &ev)
		return len(ev.Items)
	}
	add := func(n int64) {
		must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/hub", "", map[string]any{"simBytes": n}), 200)
	}
	add(500_000_000) // 50 % of the remaining: under the warning level
	if count() != 0 {
		t.Fatal("warned too early")
	}
	add(400_000_000) // past 80 %
	if count() != 1 {
		t.Fatal("no warning at 80 %")
	}
	add(50_000_000)  // still under the limit: no second warning
	add(100_000_000) // past the limit
	if count() != 2 {
		t.Fatalf("want a second warning at the limit, got %d", count())
	}
}

// Firmware updates: cameras first, then the hub; progress on the real-time channel; one at a time.
func TestFirmwareUpdate(t *testing.T) {
	hub.SetUpdateStep(40 * time.Millisecond)
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	ws := e.openWS(t, local, "wss://"+e.hubAddr+"/api/v1/ws", tok)
	var u api.Updates
	must(t, do(t, local, "GET", e.localURL("/api/v1/updates"), tok, nil), 200).json(t, &u)
	if u.State != "idle" || len(u.Targets) != 2 || u.Targets[0].Available == nil {
		t.Fatalf("before: %+v", u)
	}
	must(t, do(t, local, "POST", e.localURL("/api/v1/updates/install"), tok, map[string]any{}), 202).json(t, &u)
	if strings.Join(u.Queue, ",") != camID+",hub" {
		t.Fatalf("queue %v: cameras first, hub last", u.Queue)
	}
	if r := do(t, local, "POST", e.localURL("/api/v1/updates/install"), tok, map[string]any{}); r.code() != "UPDATE_RUNNING" {
		t.Fatalf("second install: %d %s", r.status, r.code())
	}
	sawRestart := false
	ws.untilWithin(t, 10*time.Second, func(m api.Message) bool {
		if m.Type != "update.progress" {
			return false
		}
		var w struct{ Updates api.Updates }
		remarshal(m.Data, &w)
		p := w.Updates
		sawRestart = sawRestart || p.State == "restarting"
		return p.State == "done"
	})
	if !sawRestart {
		t.Fatal("no restarting stage reported")
	}
	must(t, do(t, local, "GET", e.localURL("/api/v1/updates"), tok, nil), 200).json(t, &u)
	for _, x := range u.Targets {
		if x.Available != nil || x.Current != "0.2.0-mock" {
			t.Fatalf("not updated: %+v", x)
		}
	}
	var h api.Hub
	must(t, do(t, local, "GET", e.localURL("/api/v1/hub"), tok, nil), 200).json(t, &h)
	if h.Firmware != "0.2.0-mock" {
		t.Fatalf("hub firmware %s", h.Firmware)
	}
}

// SMS fallback: numbers validated, test text, alerts texted only when they cannot be pushed,
// one per type per hour, 10 a day.
func TestSMSFallback(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	if r := do(t, local, "PUT", e.localURL("/api/v1/sms"), tok, map[string]any{"enabled": true, "numbers": []map[string]string{{"name": "Me", "phone": "98765"}}}); r.status != 400 {
		t.Fatalf("bad number accepted: %d", r.status)
	}
	nums := []map[string]string{{"name": "Priya", "phone": "+919876543210"}, {"name": "Arun (emergency)", "phone": "+919812345678"}}
	must(t, do(t, local, "PUT", e.localURL("/api/v1/sms"), tok, map[string]any{"enabled": true, "numbers": nums}), 200)
	var test struct {
		Sent int
		SMS  api.SMSSettings
	}
	must(t, do(t, local, "POST", e.localURL("/api/v1/sms/test"), tok, nil), 202).json(t, &test)
	if test.Sent != 2 || test.SMS.SentToday != 2 || test.SMS.DailyCap != 10 {
		t.Fatalf("test: %+v", test)
	}
	outbox := func() []api.SMSRecord {
		var d hub.DebugInfo
		must(t, do(t, http.DefaultClient, "GET", e.debug.URL+"/debug/state", "", nil), 200).json(t, &d)
		return d.SMSOutbox
	}
	motion := func() {
		must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]any{"type": "motion", "cameraId": camID}), 201)
	}
	motion() // internet up: pushed, no text
	if n := len(outbox()); n != 2 {
		t.Fatalf("texted while online: %d", n)
	}
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/hub", "", map[string]any{"internetPath": "none"}), 200)
	waitFor(t, "relay link down", func() bool {
		var d hub.DebugInfo
		do(t, http.DefaultClient, "GET", e.debug.URL+"/debug/state", "", nil).json(t, &d)
		return !d.RelayConnected
	})
	before := len(outbox())
	motion()
	box := outbox()
	if len(box) != before+2 || !strings.Contains(box[len(box)-1].Text, "movement at Gate") {
		t.Fatalf("no alert text: %+v", box[before:])
	}
	motion() // same type within the hour: not texted again
	if len(outbox()) != before+2 {
		t.Fatal("texted the same alert type twice in an hour")
	}
}

// Arming by location: the hub asks three times, then switches to Away itself; optional Home on arrival.
func TestAutoArm(t *testing.T) {
	e, tok, _ := setupClaimed(t)
	local := e.localClient()
	var info hub.DebugInfo
	must(t, do(t, http.DefaultClient, "GET", e.debug.URL+"/debug/state", "", nil), 200).json(t, &info)
	var a api.AutoArm
	must(t, do(t, local, "PUT", e.localURL("/api/v1/auto-arm"), tok, map[string]bool{"enabled": true}), 200).json(t, &a)
	if a.ConfirmationsLeft != 3 {
		t.Fatalf("confirmations %d", a.ConfirmationsLeft)
	}
	presence := func(state string) {
		must(t, do(t, http.DefaultClient, "PUT", e.relayURL+"/v1/hubs/"+info.HubID+"/presence", owner, map[string]string{"deviceId": "phone-1", "state": state}), 204)
	}
	mode := func() string {
		var m struct{ Mode string }
		must(t, do(t, local, "GET", e.localURL("/api/v1/mode"), tok, nil), 200).json(t, &m)
		return m.Mode
	}
	setMode := func(m string) {
		must(t, do(t, local, "PUT", e.localURL("/api/v1/mode"), tok, map[string]string{"mode": m}), 200)
	}
	events := func(typ string) int {
		var ev struct{ Items []api.Event }
		must(t, do(t, local, "GET", e.localURL("/api/v1/events?type="+typ), tok, nil), 200).json(t, &ev)
		return len(ev.Items)
	}
	for i := 1; i <= 3; i++ {
		setMode("home")
		presence("home")
		presence("away")
		waitFor(t, "the hub to ask", func() bool { return events("everyone_left") == i })
		presence("away") // the phone reports again: no second question
		time.Sleep(50 * time.Millisecond)
		if n := events("everyone_left"); n != i {
			t.Fatalf("asked %d times", n)
		}
		if mode() != "home" {
			t.Fatal("switched without asking")
		}
		setMode("away") // the person agrees
	}
	must(t, do(t, local, "GET", e.localURL("/api/v1/auto-arm"), tok, nil), 200).json(t, &a)
	if a.ConfirmationsLeft != 0 || a.Phones != 1 {
		t.Fatalf("after three yeses: %+v", a)
	}
	setMode("home")
	presence("home")
	presence("away")
	waitFor(t, "the hub to switch itself", func() bool { return mode() == "away" })
	if events("auto_mode") != 1 {
		t.Fatal("no auto_mode event")
	}
	// Home on arrival is off by default; turn it on.
	presence("home")
	time.Sleep(100 * time.Millisecond)
	if mode() != "away" {
		t.Fatal("switched to Home without being asked to")
	}
	must(t, do(t, local, "PUT", e.localURL("/api/v1/auto-arm"), tok, map[string]bool{"enabled": true, "disarmOnArrival": true}), 200)
	presence("away")
	presence("home")
	waitFor(t, "Home on arrival", func() bool { return mode() == "home" })
}

// Labels (Phase 3): the hub says what it recognises; events carry labels; members choose which
// labels alert (animals are off by default); the event list filters by label.
func TestLabels(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	var h api.Hub
	must(t, do(t, local, "GET", e.localURL("/api/v1/hub"), tok, nil), 200).json(t, &h)
	if strings.Join(h.Features.Labels, ",") != "person,vehicle,animal" {
		t.Fatalf("features.labels %v", h.Features.Labels)
	}
	raise := func(label string) api.Event {
		var ev api.Event
		must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]any{"type": "motion", "cameraId": camID, "labels": []string{label}}), 201).json(t, &ev)
		return ev
	}
	v := raise("vehicle")
	a := raise("animal")
	if strings.Join(v.Labels, ",") != "vehicle" || !v.Alerted {
		t.Fatalf("vehicle: labels %v alerted %v", v.Labels, v.Alerted)
	}
	if a.Alerted {
		t.Fatal("an animal alerted although animals are off by default")
	}
	var list struct{ Items []api.Event }
	must(t, do(t, local, "GET", e.localURL("/api/v1/events?label=vehicle"), tok, nil), 200).json(t, &list)
	if len(list.Items) != 1 || list.Items[0].ID != v.ID {
		t.Fatalf("label filter: %+v", list.Items)
	}
	if r := do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]any{"type": "motion", "cameraId": camID, "labels": []string{"dragon"}}); r.status != 400 {
		t.Fatalf("unknown label accepted: %d", r.status)
	}
}

// Cloud backup (Phase 3): off by default; important clips are sealed with the home key before
// they leave the hub; un-marking deletes the copy.
func TestCloudBackup(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	var info hub.DebugInfo
	must(t, do(t, http.DefaultClient, "GET", e.debug.URL+"/debug/state", "", nil), 200).json(t, &info)
	var ev api.Event
	must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", map[string]any{"type": "motion", "cameraId": camID}), 201).json(t, &ev)
	must(t, do(t, local, "PATCH", e.localURL("/api/v1/events/"+ev.ID), tok, map[string]bool{"important": true}), 200)
	var b api.BackupSettings
	must(t, do(t, local, "GET", e.localURL("/api/v1/backup"), tok, nil), 200).json(t, &b)
	if b.Enabled || b.Clips != 0 {
		t.Fatalf("backup on by default: %+v", b)
	}
	must(t, do(t, local, "PUT", e.localURL("/api/v1/backup"), tok, map[string]bool{"enabled": true}), 200)
	waitFor(t, "the important clip to be backed up", func() bool {
		var x api.Event
		do(t, local, "GET", e.localURL("/api/v1/events/"+ev.ID), tok, nil).json(t, &x)
		return x.BackedUp
	})
	var list struct {
		Items     []struct{ ID, EventID, KeyID string }
		UsedBytes int64
	}
	must(t, do(t, http.DefaultClient, "GET", e.relayURL+"/v1/hubs/"+info.HubID+"/backups", owner, nil), 200).json(t, &list)
	if len(list.Items) != 1 || list.Items[0].EventID != ev.ID {
		t.Fatalf("relay list: %+v", list)
	}
	var dl struct{ URL, KeyID string }
	must(t, do(t, http.DefaultClient, "GET", e.relayURL+"/v1/hubs/"+info.HubID+"/backups/"+list.Items[0].ID+"/download", owner, nil), 200).json(t, &dl)
	res, err := http.Get(dl.URL)
	if err != nil || res.StatusCode != 200 {
		t.Fatalf("download: %v %v", err, res)
	}
	sealed, _ := io.ReadAll(res.Body)
	res.Body.Close()
	if bytes.Contains(sealed, []byte("ftyp")) {
		t.Fatal("the stored copy is not encrypted")
	}
	var hk api.HomeKeyResponse
	must(t, do(t, local, "GET", e.localURL("/api/v1/home-key"), tok, nil), 200).json(t, &hk)
	clip, err := api.Open(hk.Key, sealed, []byte(info.HubID+"|"+ev.ID+"|clip"))
	if err != nil || !bytes.Contains(clip[:16], []byte("ftyp")) {
		t.Fatalf("does not open with the home key: %v", err)
	}
	// A stranger cannot list this home's backups.
	if r := do(t, http.DefaultClient, "GET", e.relayURL+"/v1/hubs/"+info.HubID+"/backups", "dev:uid-stranger:x@example.com", nil); r.status != 404 && r.status != 403 {
		t.Fatalf("stranger saw backups: %d", r.status)
	}
	must(t, do(t, local, "PATCH", e.localURL("/api/v1/events/"+ev.ID), tok, map[string]bool{"important": false}), 200)
	waitFor(t, "the copy to be deleted", func() bool {
		do(t, http.DefaultClient, "GET", e.relayURL+"/v1/hubs/"+info.HubID+"/backups", owner, nil).json(t, &list)
		return len(list.Items) == 0
	})
	if r, _ := http.Get(dl.URL); r.StatusCode != 404 {
		t.Fatalf("object still there: %d", r.StatusCode)
	}

	// Un-marked while the upload is still under way: nothing may stay behind, and the space used
	// must come back to zero (a hidden record would eat the 1 GB).
	for range 5 {
		must(t, do(t, local, "PATCH", e.localURL("/api/v1/events/"+ev.ID), tok, map[string]bool{"important": true}), 200)
		must(t, do(t, local, "PATCH", e.localURL("/api/v1/events/"+ev.ID), tok, map[string]bool{"important": false}), 200)
	}
	time.Sleep(300 * time.Millisecond)
	waitFor(t, "no copies and no space used", func() bool {
		do(t, http.DefaultClient, "GET", e.relayURL+"/v1/hubs/"+info.HubID+"/backups", owner, nil).json(t, &list)
		return len(list.Items) == 0 && list.UsedBytes == 0
	})
}

// Critical alerts (Phase 3): only for members who chose them, only security alerts while Away or Night.
func TestCriticalAlerts(t *testing.T) {
	e, tok, camID := setupClaimed(t)
	local := e.localClient()
	pushes := e.pushStream(t, owner)
	next := func() relay.PushRecord {
		select {
		case p := <-pushes:
			return p
		case <-time.After(5 * time.Second):
			t.Fatal("no push")
		}
		return relay.PushRecord{}
	}
	raise := func(typ string) {
		body := map[string]string{"type": typ}
		if typ != "hub_on_battery" {
			body["cameraId"] = camID
		}
		must(t, do(t, http.DefaultClient, "POST", e.debug.URL+"/debug/events", "", body), 201)
	}
	raise("motion")
	if next().Data["critical"] != "" {
		t.Fatal("critical without being chosen")
	}
	var p api.NotificationPrefs
	must(t, do(t, local, "GET", e.localURL("/api/v1/me/notifications"), tok, nil), 200).json(t, &p)
	p.Critical = true
	must(t, do(t, local, "PUT", e.localURL("/api/v1/me/notifications"), tok, p), 200)
	raise("motion") // Away (the default after claim)
	if next().Data["critical"] != "1" {
		t.Fatal("not critical in Away")
	}
	raise("hub_on_battery")
	if next().Data["critical"] != "" {
		t.Fatal("a hub alert was marked critical")
	}
}
