package hub

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"strconv"
	"sync"
	"sync/atomic"
	"time"

	webrtc "github.com/pion/webrtc/v4"
	"github.com/pion/webrtc/v4/pkg/media"

	"sconce.dev/mockhub/internal/api"
	"sconce.dev/mockhub/internal/assets"
)

const (
	heartbeatIntervalS = 5
	idleTimeoutS       = 15
	mjpegKbps          = 4000
)

type liveSession struct {
	id, cameraID, transport string
	p                       Principal
	mu                      sync.Mutex
	quality                 string
	lastBeat                atomic.Int64
	ctx                     context.Context
	cancel                  context.CancelFunc
	pc                      *webrtc.PeerConnection
	qualityCh               chan string
	streaming               atomic.Bool
	audio                   bool
	heardBytes              int64 // phone audio played on the speaker (talk turn held); under Hub.mu
}

func (s *liveSession) getQuality() string {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.quality
}

// ---- H.264 sample loops ----

type accessUnit struct {
	data []byte // Annex B, all NAL units of one frame
	key  bool
}

var (
	auOnce sync.Once
	auMap  map[string][]accessUnit
)

func accessUnits(q string) []accessUnit {
	auOnce.Do(func() {
		auMap = map[string][]accessUnit{}
		for name, raw := range assets.Live {
			auMap[name] = buildAUs(raw)
		}
	})
	return auMap[q]
}

// splitAnnexB returns NAL units without start codes.
func splitAnnexB(b []byte) [][]byte {
	var nals [][]byte
	start := -1
	for i := 0; i+2 < len(b); i++ {
		if b[i] == 0 && b[i+1] == 0 && b[i+2] == 1 {
			if start >= 0 {
				end := i
				if end > start && b[end-1] == 0 {
					end--
				}
				nals = append(nals, b[start:end])
			}
			start = i + 3
			i += 2
		}
	}
	if start >= 0 && start < len(b) {
		nals = append(nals, b[start:])
	}
	return nals
}

// buildAUs groups NAL units into frames: parameter sets travel with the next slice.
func buildAUs(b []byte) []accessUnit {
	var out []accessUnit
	var buf []byte
	key := false
	for _, n := range splitAnnexB(b) {
		if len(n) == 0 {
			continue
		}
		typ := n[0] & 0x1f
		buf = append(buf, 0, 0, 0, 1)
		buf = append(buf, n...)
		if typ == 5 {
			key = true
		}
		if typ == 1 || typ == 5 {
			out = append(out, accessUnit{data: buf, key: key})
			buf, key = nil, false
		}
	}
	return out
}

// ---- endpoints ----

func validQuality(q string) bool { _, ok := assets.LiveFPS[q]; return ok }

func (h *Hub) sessionView(s *liveSession, answer *string, night bool) api.LiveSession {
	v := api.LiveSession{SessionID: s.id, CameraID: s.cameraID, Transport: s.transport, Quality: s.getQuality(),
		HeartbeatIntervalS: heartbeatIntervalS, IdleTimeoutS: idleTimeoutS, SDPAnswer: answer, NightVision: night}
	if s.transport == "mjpeg" {
		u := "/api/v1/live/" + s.id + "/stream.mjpeg"
		v.MJPEGURL = &u
		v.EstKbps = mjpegKbps
	} else {
		v.EstKbps = assets.LiveKbps[v.Quality]
	}
	return v
}

func (h *Hub) startLive(w http.ResponseWriter, r *http.Request) error {
	var req api.LiveRequest
	if err := api.ReadJSON(r, &req); err != nil {
		return err
	}
	if req.Quality == "" {
		req.Quality = "low"
	}
	if !validQuality(req.Quality) {
		return api.Validation("quality", "Quality must be low, medium or high.")
	}
	switch req.Transport {
	case "mjpeg":
		if viaRelay(r) {
			return api.Err(400, "TRANSPORT_NOT_ALLOWED", "MJPEG is only available on the home network.")
		}
	case "webrtc":
		if req.SDPOffer == "" {
			return api.Validation("sdpOffer", "sdpOffer is required for webrtc.")
		}
	default:
		return api.Validation("transport", "Transport must be webrtc or mjpeg.")
	}
	p := principalOf(r)
	h.mu.Lock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		h.mu.Unlock()
		return err
	}
	if c.Privacy {
		h.mu.Unlock()
		return errPrivate()
	}
	if !c.Online {
		h.mu.Unlock()
		return api.Err(503, "CAMERA_OFFLINE", "The camera is not connected.")
	}
	if len(h.live) >= h.cfg.MaxLiveSessions {
		h.mu.Unlock()
		e := api.Err(503, "STREAM_BUSY", fmt.Sprintf("%d live views are already open.", len(h.live)))
		e.RetryAfterS = 20
		return e
	}
	ctx, cancel := context.WithCancel(context.Background())
	s := &liveSession{id: api.RandomID("live_"), cameraID: c.ID, transport: req.Transport, p: p, quality: req.Quality,
		ctx: ctx, cancel: cancel, qualityCh: make(chan string, 1), audio: req.Audio && req.Transport == "webrtc"}
	s.lastBeat.Store(time.Now().UnixNano())
	h.live[s.id] = s
	h.logLocked("live_viewed", p.UID, c.ID, map[string]string{"remote": strconv.FormatBool(viaRelay(r))})
	night := h.cameraViewLocked(c).NightVision
	var ice []webrtc.ICEServer
	if h.st.ICE != nil {
		for _, srv := range h.st.ICE.ICEServers {
			ice = append(ice, webrtc.ICEServer{URLs: srv.URLs, Username: srv.Username, Credential: srv.Credential})
		}
	}
	h.mu.Unlock()

	var answer *string
	if req.Transport == "webrtc" {
		sdp, err := h.negotiate(s, req.SDPOffer, ice)
		if err != nil {
			h.endLive(s.id, "")
			return api.Validation("sdpOffer", "Could not use this offer: "+err.Error())
		}
		answer = &sdp
	}
	go h.watchLive(s)
	api.WriteJSON(w, 201, h.sessionView(s, answer, night))
	return nil
}

// negotiate answers a non-trickle WebRTC offer (section 7.6) and starts sending video.
func (h *Hub) negotiate(s *liveSession, offer string, ice []webrtc.ICEServer) (string, error) {
	me := &webrtc.MediaEngine{}
	if err := me.RegisterDefaultCodecs(); err != nil {
		return "", err
	}
	wapi := webrtc.NewAPI(webrtc.WithMediaEngine(me))
	pc, err := wapi.NewPeerConnection(webrtc.Configuration{ICEServers: ice})
	if err != nil {
		return "", err
	}
	s.pc = pc
	track, err := webrtc.NewTrackLocalStaticSample(webrtc.RTPCodecCapability{MimeType: webrtc.MimeTypeH264}, "video", "sconce-"+s.cameraID)
	if err != nil {
		return "", err
	}
	sender, err := pc.AddTrack(track)
	if err != nil {
		return "", err
	}
	go func() {
		buf := make([]byte, 1500)
		for {
			if _, _, err := sender.Read(buf); err != nil {
				return
			}
		}
	}()
	var audioTrack *webrtc.TrackLocalStaticSample
	if s.audio {
		if audioTrack, err = h.addAudio(s, pc); err != nil {
			return "", err
		}
	}
	connected := make(chan struct{})
	var once sync.Once
	pc.OnConnectionStateChange(func(st webrtc.PeerConnectionState) {
		switch st {
		case webrtc.PeerConnectionStateConnected:
			once.Do(func() { close(connected) })
		case webrtc.PeerConnectionStateFailed:
			go h.endLive(s.id, "failed")
		}
	})
	if err := pc.SetRemoteDescription(webrtc.SessionDescription{Type: webrtc.SDPTypeOffer, SDP: offer}); err != nil {
		return "", err
	}
	ans, err := pc.CreateAnswer(nil)
	if err != nil {
		return "", err
	}
	gathered := webrtc.GatheringCompletePromise(pc)
	if err := pc.SetLocalDescription(ans); err != nil {
		return "", err
	}
	select {
	case <-gathered:
	case <-time.After(3 * time.Second):
	}
	go h.pumpVideo(s, track, connected)
	if audioTrack != nil {
		go h.pumpAudio(s, audioTrack, connected)
	}
	return pc.LocalDescription().SDP, nil
}

func (h *Hub) pumpVideo(s *liveSession, track *webrtc.TrackLocalStaticSample, connected chan struct{}) {
	select {
	case <-connected:
	case <-s.ctx.Done():
		return
	case <-time.After(20 * time.Second):
		h.endLive(s.id, "failed")
		return
	}
	q := s.getQuality()
	aus := accessUnits(q)
	dur := time.Second / time.Duration(assets.LiveFPS[q])
	tick := time.NewTicker(dur)
	defer tick.Stop()
	i := 0
	for {
		select {
		case <-s.ctx.Done():
			return
		case nq := <-s.qualityCh:
			// Each loop starts with SPS/PPS and a keyframe, so switching is clean.
			q, aus, i = nq, accessUnits(nq), 0
			dur = time.Second / time.Duration(assets.LiveFPS[q])
			tick.Reset(dur)
		case <-tick.C:
			if err := track.WriteSample(media.Sample{Data: aus[i].data, Duration: dur}); err != nil {
				h.endLive(s.id, "failed")
				return
			}
			i = (i + 1) % len(aus)
		}
	}
}

// watchLive ends a session on missed heartbeats or when its camera goes offline.
func (h *Hub) watchLive(s *liveSession) {
	t := time.NewTicker(time.Second)
	defer t.Stop()
	for {
		select {
		case <-s.ctx.Done():
			return
		case <-t.C:
			if time.Since(time.Unix(0, s.lastBeat.Load())) > idleTimeoutS*time.Second {
				h.endLive(s.id, "idle")
				return
			}
			h.mu.Lock()
			c, err := h.camLocked(s.cameraID)
			offline := err != nil || !c.Online
			h.mu.Unlock()
			if offline {
				h.endLive(s.id, "camera_offline")
				return
			}
		}
	}
}

// endLive stops a session. reason "" means the app stopped it (no live.ended message).
func (h *Hub) endLive(id, reason string) {
	h.mu.Lock()
	s := h.live[id]
	delete(h.live, id)
	if s != nil {
		h.releaseTalkLocked(s)
	}
	if s != nil && reason != "" {
		h.broadcastLocked("live.ended", map[string]string{"sessionId": id, "reason": reason})
	}
	h.mu.Unlock()
	if s == nil {
		return
	}
	s.cancel()
	if s.pc != nil {
		if err := s.pc.Close(); err != nil {
			log.Printf("hub: closing peer connection: %v", err)
		}
	}
}

// liveFor returns the caller's own session.
func (h *Hub) liveFor(r *http.Request) (*liveSession, error) {
	h.mu.Lock()
	defer h.mu.Unlock()
	s := h.live[r.PathValue("sid")]
	if s == nil || s.p.UID != principalOf(r).UID {
		return nil, api.NotFound()
	}
	return s, nil
}

func (h *Hub) liveHeartbeat(w http.ResponseWriter, r *http.Request) error {
	s, err := h.liveFor(r)
	if err != nil {
		return err
	}
	s.lastBeat.Store(time.Now().UnixNano())
	w.WriteHeader(204)
	return nil
}

func (h *Hub) patchLive(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Quality string `json:"quality"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if !validQuality(body.Quality) {
		return api.Validation("quality", "Quality must be low, medium or high.")
	}
	s, err := h.liveFor(r)
	if err != nil {
		return err
	}
	s.mu.Lock()
	s.quality = body.Quality
	s.mu.Unlock()
	select {
	case s.qualityCh <- body.Quality:
	default:
		<-s.qualityCh
		s.qualityCh <- body.Quality
	}
	s.lastBeat.Store(time.Now().UnixNano())
	api.WriteJSON(w, 200, h.sessionView(s, nil, false))
	return nil
}

func (h *Hub) stopLive(w http.ResponseWriter, r *http.Request) error {
	s, err := h.liveFor(r)
	if err != nil {
		return err
	}
	h.endLive(s.id, "")
	w.WriteHeader(204)
	return nil
}

// mjpegStream serves multipart JPEG frames for an MJPEG session.
func (h *Hub) mjpegStream(w http.ResponseWriter, r *http.Request) error {
	s, err := h.liveFor(r)
	if err != nil {
		return err
	}
	if s.transport != "mjpeg" {
		return api.Err(400, "TRANSPORT_NOT_ALLOWED", "This session is not MJPEG.")
	}
	if viaRelay(r) {
		return api.Err(400, "TRANSPORT_NOT_ALLOWED", "MJPEG is only available on the home network.")
	}
	if !s.streaming.CompareAndSwap(false, true) {
		return api.Err(409, "CONFLICT", "This session is already streaming.")
	}
	defer s.streaming.Store(false)
	flusher, _ := w.(http.Flusher)
	w.Header().Set("Content-Type", "multipart/x-mixed-replace; boundary=frame")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(200)
	for {
		fps := assets.LiveFPS[s.getQuality()]
		frame := frameNow()
		if _, err := fmt.Fprintf(w, "--frame\r\nContent-Type: image/jpeg\r\nContent-Length: %d\r\n\r\n", len(frame)); err != nil {
			return nil
		}
		if _, err := w.Write(append(frame, '\r', '\n')); err != nil {
			return nil
		}
		if flusher != nil {
			flusher.Flush()
		}
		select {
		case <-r.Context().Done():
			return nil
		case <-s.ctx.Done():
			return nil
		case <-time.After(time.Second / time.Duration(fps)):
		}
	}
}
