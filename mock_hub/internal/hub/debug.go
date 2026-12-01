package hub

import (
	"encoding/json"
	"errors"
	"fmt"
	"html/template"
	"net/http"
	"net/url"

	qrcode "github.com/skip2/go-qrcode"

	"sconce.dev/mockhub/internal/api"
)

// DebugHandler serves the mock-only control endpoints (plain HTTP, debug port).
// Nothing here is part of the contract.
func (h *Hub) DebugHandler() http.Handler {
	m := http.NewServeMux()
	m.HandleFunc("GET /debug", h.debugIndex)
	m.HandleFunc("GET /debug/qr.png", func(w http.ResponseWriter, r *http.Request) {
		png, err := qrcode.Encode(r.URL.Query().Get("text"), qrcode.Medium, 320)
		if err != nil {
			api.WriteErr(w, api.Validation("text", err.Error()))
			return
		}
		w.Header().Set("Content-Type", "image/png")
		_, _ = w.Write(png)
	})
	m.HandleFunc("GET /debug/state", api.Handler(h.debugState))
	m.HandleFunc("POST /debug/events", api.Handler(h.debugEvent))
	// Everything the hub keeps, for tests that check what the app did (recordings left out).
	m.HandleFunc("GET /debug/hub-state", api.Handler(func(w http.ResponseWriter, r *http.Request) error {
		h.mu.Lock()
		raw, err := json.Marshal(h.st)
		h.mu.Unlock()
		if err != nil {
			return err
		}
		var out map[string]any
		_ = json.Unmarshal(raw, &out)
		delete(out, "messageAudio")
		api.WriteJSON(w, 200, out)
		return nil
	}))
	m.HandleFunc("POST /debug/hub", api.Handler(h.debugHub))
	m.HandleFunc("POST /debug/cameras/{id}", api.Handler(h.debugCamera))
	m.HandleFunc("POST /debug/factory-reset", api.Handler(func(w http.ResponseWriter, r *http.Request) error {
		if err := h.FactoryReset(); err != nil {
			return err
		}
		w.WriteHeader(204)
		return nil
	}))
	return m
}

// DebugInfo is what GET /debug/state returns.
type DebugInfo struct {
	HubID          string          `json:"hubId"`
	QR             string          `json:"qr"`
	ClaimCode      string          `json:"claimCode"`
	SoftAPSSID     string          `json:"softApSsid"`
	SoftAPPassword string          `json:"softApPassword"`
	CertSHA256     string          `json:"certSha256"`
	Claimed        bool            `json:"claimed"`
	Owner          string          `json:"owner"`
	Members        []api.Member    `json:"members"`
	WiFi           string          `json:"wifi"`
	RelayConnected bool            `json:"relayConnected"`
	LiveSessions   int             `json:"liveSessions"`
	FactoryCameras []debugFactory  `json:"factoryCameras"`
	SMSOutbox      []api.SMSRecord `json:"smsOutbox"`
	Hub            api.Hub         `json:"hub"`
}

type debugFactory struct {
	FactoryCamera
	QR      string `json:"qr"`
	Adopted bool   `json:"adopted"`
}

func (h *Hub) debugInfo() DebugInfo {
	h.mu.Lock()
	defer h.mu.Unlock()
	d := DebugInfo{HubID: h.cfg.HubID, QR: h.QR(), ClaimCode: h.claim, SoftAPSSID: api.SoftAPSSID(h.cfg.HubID),
		SoftAPPassword: api.SoftAPPassword(h.claim, h.cfg.HubID), CertSHA256: h.certSHA, Claimed: h.st.Claimed,
		Owner: h.st.Owner, Members: h.st.Members, RelayConnected: h.sim.relayConnected, LiveSessions: len(h.live),
		Hub: h.hubViewLocked()}
	if h.st.WiFi != nil {
		d.WiFi = h.st.WiFi.SSID
	}
	d.SMSOutbox = h.st.SMSLog
	for _, f := range h.factory {
		_, err := h.camLocked(f.ID)
		d.FactoryCameras = append(d.FactoryCameras, debugFactory{FactoryCamera: f, QR: f.QR(), Adopted: err == nil})
	}
	return d
}

func (h *Hub) debugState(w http.ResponseWriter, r *http.Request) error {
	api.WriteJSON(w, 200, h.debugInfo())
	return nil
}

func (h *Hub) debugEvent(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Type     string      `json:"type"`
		CameraID string      `json:"cameraId"`
		At       *[2]float64 `json:"at"` // where the movement was, fractions of the picture
		Labels   []string    `json:"labels"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	if body.Type == "" {
		body.Type = "motion"
	}
	e, err := h.RaiseEvent(body.Type, body.CameraID, body.At, body.Labels...)
	if errors.Is(err, ErrOutsideZones) {
		api.WriteJSON(w, 200, map[string]string{"ignored": err.Error()})
		return nil
	}
	if err != nil {
		return err
	}
	api.WriteJSON(w, 201, e)
	return nil
}

func (h *Hub) debugHub(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Power          *string `json:"power"`
		BatteryPercent *int    `json:"batteryPercent"`
		InternetPath   *string `json:"internetPath"`
		SIMSignal      *int    `json:"simSignal"`
		SIMBytes       *int64  `json:"simBytes"` // add this much SIM data use
		CardHealth     *string `json:"cardHealth"`
		Relay          *bool   `json:"relay"`
	}
	if err := api.ReadJSON(r, &body); err != nil {
		return err
	}
	h.mu.Lock()
	var raise []string
	if body.Power != nil {
		if *body.Power != "mains" && *body.Power != "battery" {
			h.mu.Unlock()
			return api.Validation("power", "mains or battery")
		}
		if *body.Power == "battery" && h.sim.power.Source != "battery" {
			raise = append(raise, "hub_on_battery")
		}
		h.sim.power.Source = *body.Power
		h.sim.power.MinutesLeft = nil
		if *body.Power == "battery" {
			left := 180
			h.sim.power.MinutesLeft = &left
		}
	}
	if body.BatteryPercent != nil {
		h.sim.power.BatteryPercent = *body.BatteryPercent
	}
	if body.InternetPath != nil {
		p := *body.InternetPath
		if p != "broadband" && p != "sim" && p != "none" {
			h.mu.Unlock()
			return api.Validation("internetPath", "broadband, sim or none")
		}
		if h.sim.internetPath == "broadband" && p != "broadband" {
			raise = append(raise, "hub_internet_lost")
		}
		h.sim.internetPath = p
	}
	if body.SIMSignal != nil {
		h.sim.simSignal = *body.SIMSignal
	}
	if body.SIMBytes != nil {
		h.addSIMBytesLocked(*body.SIMBytes)
	}
	if body.CardHealth != nil {
		h.sim.cardHealth = *body.CardHealth
		if *body.CardHealth == "failing" {
			raise = append(raise, "storage_low")
		}
	}
	if body.Relay != nil {
		h.sim.relayAllowed = *body.Relay
	}
	claimed := h.st.Claimed
	for _, typ := range raise {
		if claimed {
			h.createEventLocked(typ, nil, 0)
		}
	}
	h.broadcastLocked("hub.updated", map[string]any{"hub": h.hubViewLocked()})
	cut := h.sim.internetPath == "none" || !h.sim.relayAllowed
	h.mu.Unlock()
	if h.link != nil {
		if cut {
			h.link.disconnect()
		} else {
			h.link.wake()
		}
	}
	api.WriteJSON(w, 200, h.debugInfo().Hub)
	return nil
}

func (h *Hub) debugCamera(w http.ResponseWriter, r *http.Request) error {
	var body struct {
		Online         *bool `json:"online"`
		OnBattery      *bool `json:"onBattery"`
		BatteryPercent *int  `json:"batteryPercent"`
		NightVision    *bool `json:"nightVision"`
		ClearNight     bool  `json:"clearNightVision"`
		RSSI           *int  `json:"rssi"`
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
	if body.Online != nil {
		if c.Online && !*body.Online {
			defer h.createEventLocked("camera_offline", c, 0)
		}
		c.Online = *body.Online
		if c.Online {
			c.SetupState = "online"
		}
	}
	if body.OnBattery != nil {
		c.Battery.OnBattery = *body.OnBattery
	}
	if body.BatteryPercent != nil {
		was := c.Battery.Percent
		c.Battery.Percent = *body.BatteryPercent
		if c.Battery.OnBattery && was >= 20 && c.Battery.Percent < 20 {
			defer h.createEventLocked("camera_battery_low", c, 0)
		}
	}
	if body.NightVision != nil {
		v := *body.NightVision
		c.NightForce = &v
	}
	if body.ClearNight {
		c.NightForce = nil
	}
	if body.RSSI != nil {
		c.WiFi.RSSI = *body.RSSI
		switch {
		case *body.RSSI >= -65:
			c.WiFi.Quality = "good"
		case *body.RSSI >= -75:
			c.WiFi.Quality = "fair"
		default:
			c.WiFi.Quality = "poor"
		}
	}
	h.saveLocked()
	h.cameraChangedLocked(c)
	api.WriteJSON(w, 200, h.cameraViewLocked(c))
	return nil
}

var indexTmpl = template.Must(template.New("i").Funcs(template.FuncMap{"q": url.QueryEscape}).Parse(`<!doctype html>
<meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Sconce mock hub</title>
<style>body{font-family:system-ui,sans-serif;max-width:900px;margin:24px auto;padding:0 16px;line-height:1.45}
code{background:#f1f1f1;padding:1px 4px;border-radius:3px;word-break:break-all}
.qr{display:inline-block;margin:8px 16px 16px 0;vertical-align:top;width:220px}.qr img{width:200px;height:200px}
button{font-size:15px;padding:6px 12px;margin:2px}</style>
<h1>Sconce mock hub <small>{{.HubID}}</small></h1>
<p>{{if .Claimed}}Claimed by <code>{{.Owner}}</code>, {{len .Members}} member(s).{{else}}Not claimed. Scan the hub code in the app.{{end}}
Relay: {{if .RelayConnected}}connected{{else}}not connected{{end}}. Live sessions: {{.LiveSessions}}.</p>
<p>Temporary Wi-Fi (simulated): <code>{{.SoftAPSSID}}</code> / <code>{{.SoftAPPassword}}</code><br>
Certificate SHA-256: <code>{{.CertSHA256}}</code></p>
<h2>QR codes</h2>
<div class="qr"><img src="/debug/qr.png?text={{q .QR}}" alt="hub QR"><br><b>Hub</b><br><code>{{.QR}}</code></div>
{{range .FactoryCameras}}<div class="qr"><img src="/debug/qr.png?text={{q .QR}}" alt="camera QR"><br><b>{{.ID}}</b>{{if .Adopted}} (added){{end}}<br><code>{{.QR}}</code></div>{{end}}
<h2>Make things happen</h2>
<p><button onclick="post('/debug/events',{type:'motion'})">Motion</button>
<button onclick="post('/debug/events',{type:'person'})">Person</button>
<button onclick="post('/debug/events',{type:'tamper'})">Tamper</button>
<button onclick="post('/debug/events',{type:'motion',labels:['vehicle']})">Vehicle</button>
<button onclick="post('/debug/events',{type:'motion',labels:['animal']})">Animal</button>
<button onclick="post('/debug/hub',{power:'battery'})">Hub on battery</button>
<button onclick="post('/debug/hub',{power:'mains'})">Mains back</button>
<button onclick="post('/debug/hub',{internetPath:'sim'})">Broadband down (SIM)</button>
<button onclick="post('/debug/hub',{internetPath:'broadband'})">Broadband back</button>
<button onclick="post('/debug/hub',{internetPath:'none'})">No internet</button>
<button onclick="post('/debug/hub',{simBytes:500000000})">+500 MB SIM data</button>
<button onclick="if(confirm('Wipe the mock hub?'))post('/debug/factory-reset',{})">Factory reset</button></p>
{{if .SMSOutbox}}<h2>Texts the hub sent (SMS fallback)</h2><ul>{{range .SMSOutbox}}<li><code>{{.To}}</code> {{.At.Format "15:04"}}: {{.Text}}</li>{{end}}</ul>{{end}}
{{range .FactoryCameras}}{{if .Adopted}}<p>{{.ID}}:
<button onclick="post('/debug/cameras/{{.ID}}',{online:false})">Go offline</button>
<button onclick="post('/debug/cameras/{{.ID}}',{online:true})">Come back</button>
<button onclick="post('/debug/cameras/{{.ID}}',{nightVision:true})">Night vision on</button>
<button onclick="post('/debug/cameras/{{.ID}}',{clearNightVision:true})">Night vision by clock</button>
<button onclick="post('/debug/cameras/{{.ID}}',{onBattery:true,batteryPercent:15})">Low battery</button></p>{{end}}{{end}}
<p>Wi-Fi setup in the mock: password <code>wrongpass</code> fails, network <code>NoInternet</code> has no internet.
State: <a href="/debug/state">/debug/state</a>, pushes: <a href="/debug/relay/pushes">/debug/relay/pushes</a>.</p>
<script>
async function post(p,b){const r=await fetch(p,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(b)});
if(!r.ok)alert(await r.text());else location.reload()}
</script>`))

func (h *Hub) debugIndex(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	if err := indexTmpl.Execute(w, h.debugInfo()); err != nil {
		fmt.Fprint(w, err)
	}
}
