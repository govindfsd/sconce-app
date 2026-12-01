package hub

import (
	"fmt"
	"io"
	"net/http"
	"slices"
	"strings"
	"time"

	"github.com/pion/webrtc/v4"
	"github.com/pion/webrtc/v4/pkg/media"

	"sconce.dev/mockhub/internal/api"
)

// Sound and talk (section 7.6a): the camera's speaker plays a siren, a recorded message, or one
// person talking. The mock keeps the state and sends Opus silence as the camera's microphone.

const (
	maxMessages      = 6
	maxMessageBytes  = 400 * 1024
	maxMessageSecs   = 15.0
	defaultSirenSecs = 30
)

// opusSilence is one 20 ms Opus frame of silence.
var opusSilence = []byte{0xf8, 0xff, 0xfe}

func (h *Hub) audioRoutes(m *http.ServeMux) {
	viewer, admin := api.RoleViewer, api.RoleAdmin
	m.HandleFunc("POST /api/v1/live/{sid}/talk", h.auth(viewer, h.postTalk))
	m.HandleFunc("POST /api/v1/cameras/{id}/sound", h.auth(viewer, h.playSound))
	m.HandleFunc("DELETE /api/v1/cameras/{id}/sound", h.auth(viewer, h.stopSound))
	m.HandleFunc("GET /api/v1/messages", h.auth(viewer, h.listMessages))
	m.HandleFunc("POST /api/v1/messages", h.auth(admin, h.addMessage))
	m.HandleFunc("GET /api/v1/messages/{id}/audio", h.auth(viewer, h.messageAudio))
	m.HandleFunc("DELETE /api/v1/messages/{id}", h.auth(admin, h.deleteMessage))
}

// addAudio adds the two-way audio track to a WebRTC session.
func (h *Hub) addAudio(s *liveSession, pc *webrtc.PeerConnection) (*webrtc.TrackLocalStaticSample, error) {
	track, err := webrtc.NewTrackLocalStaticSample(webrtc.RTPCodecCapability{MimeType: webrtc.MimeTypeOpus, ClockRate: 48000, Channels: 2}, "audio", "sconce-"+s.cameraID)
	if err != nil {
		return nil, err
	}
	if _, err := pc.AddTrack(track); err != nil {
		return nil, err
	}
	// The phone's microphone: played on the camera's speaker only while this session holds the
	// talk turn. The mock counts what it would have played.
	pc.OnTrack(func(tr *webrtc.TrackRemote, _ *webrtc.RTPReceiver) {
		buf := make([]byte, 1500)
		for {
			n, _, err := tr.Read(buf)
			if err != nil {
				return
			}
			h.mu.Lock()
			if h.talk[s.cameraID] == s.id {
				s.heardBytes += int64(n)
			}
			h.mu.Unlock()
		}
	})
	return track, nil
}

func (h *Hub) pumpAudio(s *liveSession, track *webrtc.TrackLocalStaticSample, connected chan struct{}) {
	select {
	case <-connected:
	case <-s.ctx.Done():
		return
	}
	t := time.NewTicker(20 * time.Millisecond)
	defer t.Stop()
	for {
		select {
		case <-s.ctx.Done():
			return
		case <-t.C:
			_ = track.WriteSample(media.Sample{Data: opusSilence, Duration: 20 * time.Millisecond})
		}
	}
}

// talk takes or gives back the talk turn for the session's camera. One person at a time.
func (h *Hub) postTalk(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		On bool `json:"on"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	s, err := h.liveFor(r)
	if err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if !s.audio {
		return api.Err(409, "CONFLICT", "Start live view with audio to talk.")
	}
	holder := h.talk[s.cameraID]
	switch {
	case body.On && holder != "" && holder != s.id:
		return api.Err(409, "TALK_BUSY", "Someone else is talking through this camera.")
	case body.On:
		if holder != s.id {
			h.logLocked("talked", s.p.UID, s.cameraID, nil)
		}
		h.talk[s.cameraID] = s.id
	case holder == s.id:
		delete(h.talk, s.cameraID)
	}
	if c, err := h.camLocked(s.cameraID); err == nil {
		h.cameraChangedLocked(c)
	}
	w.WriteHeader(204)
	return nil
}

// releaseTalkLocked gives back a talk turn when its session ends. Caller holds h.mu.
func (h *Hub) releaseTalkLocked(s *liveSession) {
	if h.talk[s.cameraID] == s.id {
		delete(h.talk, s.cameraID)
		if c, err := h.camLocked(s.cameraID); err == nil {
			h.cameraChangedLocked(c)
		}
	}
}

func (h *Hub) playSound(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Sound     string  `json:"sound"`
		MessageID *string `json:"messageId"`
		Seconds   int     `json:"seconds"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	if c.Privacy {
		return errPrivate()
	}
	if !c.Online {
		return api.Err(503, "CAMERA_OFFLINE", "The camera is not connected.")
	}
	var d time.Duration
	switch body.Sound {
	case "siren":
		if body.Seconds == 0 {
			body.Seconds = defaultSirenSecs
		}
		if body.Seconds < 5 || body.Seconds > 120 {
			return api.Validation("seconds", "A siren plays 5 to 120 seconds.")
		}
		d = time.Duration(body.Seconds) * time.Second
		body.MessageID = nil
	case "message":
		if body.MessageID == nil {
			return api.Validation("messageId", "Which message?")
		}
		m := h.messageLocked(*body.MessageID)
		if m == nil {
			return api.NotFound()
		}
		d = time.Duration(m.DurationS * float64(time.Second))
	default:
		return api.Validation("sound", "Sound must be siren or message.")
	}
	until := time.Now().Add(d).Truncate(time.Second).Add(time.Second)
	c.Sound = &api.Sound{Sound: body.Sound, MessageID: body.MessageID, Until: until, StartedBy: principalOf(r).UID}
	if body.Sound == "siren" {
		h.logLocked("siren", principalOf(r).UID, c.ID, nil)
	} else {
		h.logLocked("message_played", principalOf(r).UID, c.ID, map[string]string{"name": h.messageLocked(*body.MessageID).Name})
	}
	h.cameraChangedLocked(c)
	id := c.ID
	time.AfterFunc(time.Until(until), func() {
		h.mu.Lock()
		defer h.mu.Unlock()
		if c, err := h.camLocked(id); err == nil && c.Sound != nil && !c.Sound.Until.After(time.Now()) {
			c.Sound = nil
			h.cameraChangedLocked(c)
		}
	})
	api.WriteJSON(w, 202, map[string]any{"playing": c.Sound})
	return nil
}

func (h *Hub) stopSound(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	c, err := h.camLocked(r.PathValue("id"))
	if err != nil {
		return err
	}
	if c.Sound != nil {
		c.Sound = nil
		h.cameraChangedLocked(c)
	}
	w.WriteHeader(204)
	return nil
}

func (h *Hub) messageLocked(id string) *api.SpokenMessage {
	for i := range h.st.Messages {
		if h.st.Messages[i].ID == id {
			return &h.st.Messages[i]
		}
	}
	return nil
}

func (h *Hub) listMessages(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	items := h.st.Messages
	if items == nil {
		items = []api.SpokenMessage{}
	}
	api.WriteJSON(w, 200, map[string]any{"items": items})
	return nil
}

// addMessage stores a recorded message: the body is the audio (audio/mp4, AAC), name and
// duration in the query (the hub would measure the duration itself).
func (h *Hub) addMessage(w http.ResponseWriter, r *http.Request) error {
	if ct := r.Header.Get("Content-Type"); !strings.HasPrefix(ct, "audio/mp4") && !strings.HasPrefix(ct, "audio/aac") {
		return api.Validation("Content-Type", "Send the message as audio/mp4 (AAC).")
	}
	name := strings.TrimSpace(r.URL.Query().Get("name"))
	if name == "" || len([]rune(name)) > 30 {
		return api.Validation("name", "Give the message a name of at most 30 characters.")
	}
	var dur float64
	if _, err := fmt.Sscan(r.URL.Query().Get("durationS"), &dur); err != nil || dur <= 0 || dur > maxMessageSecs {
		return api.Validation("durationS", "A message is at most 15 seconds.")
	}
	data, err := io.ReadAll(io.LimitReader(r.Body, maxMessageBytes+1))
	if err != nil {
		return err
	}
	if len(data) == 0 || len(data) > maxMessageBytes {
		return api.Validation("body", "The recording is empty or too large.")
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	if len(h.st.Messages) >= maxMessages {
		return api.Err(409, "MESSAGE_LIMIT", "The hub keeps at most 6 messages.")
	}
	m := api.SpokenMessage{ID: api.RandomID("msg_"), Name: name, DurationS: dur, SizeBytes: len(data), CreatedAt: time.Now().Truncate(time.Second)}
	h.st.Messages = append(h.st.Messages, m)
	if h.st.MessageAudio == nil {
		h.st.MessageAudio = map[string][]byte{}
	}
	h.st.MessageAudio[m.ID] = data
	h.logLocked("message_added", principalOf(r).UID, "", map[string]string{"name": name})
	h.saveLocked()
	h.broadcastLocked("messages.updated", map[string]any{"items": slices.Clone(h.st.Messages)})
	api.WriteJSON(w, 201, m)
	return nil
}

func (h *Hub) messageAudio(w http.ResponseWriter, r *http.Request) error {
	h.mu.Lock()
	data, ok := h.st.MessageAudio[r.PathValue("id")]
	h.mu.Unlock()
	if !ok {
		return api.NotFound()
	}
	w.Header().Set("Content-Type", "audio/mp4")
	_, _ = w.Write(data)
	return nil
}

func (h *Hub) deleteMessage(w http.ResponseWriter, r *http.Request) error {
	id := r.PathValue("id")
	h.mu.Lock()
	defer h.mu.Unlock()
	gone := h.messageLocked(id)
	if gone == nil {
		return api.NotFound()
	}
	h.logLocked("message_removed", principalOf(r).UID, "", map[string]string{"name": gone.Name})
	out := []api.SpokenMessage{}
	for _, m := range h.st.Messages {
		if m.ID != id {
			out = append(out, m)
		}
	}
	h.st.Messages = out
	delete(h.st.MessageAudio, id)
	h.saveLocked()
	h.broadcastLocked("messages.updated", map[string]any{"items": slices.Clone(h.st.Messages)})
	w.WriteHeader(204)
	return nil
}
