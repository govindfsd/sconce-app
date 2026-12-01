package api

import "time"

// ---- Hub API (section 7) ----

type Features struct {
	Person bool     `json:"person"`
	Labels []string `json:"labels"` // what the hub can recognise, e.g. person, vehicle, animal
	BLE    bool     `json:"ble"`
	Talk   bool     `json:"talk"`
	Siren  bool     `json:"siren"`
	Zones  bool     `json:"zones"`
}

type Limits struct {
	MaxCameras      int `json:"maxCameras"`
	MaxLiveSessions int `json:"maxLiveSessions"`
}

type SIM struct {
	Present                bool    `json:"present"`
	Signal                 *int    `json:"signal"`
	Operator               *string `json:"operator"`
	DataUsedThisMonthBytes int64   `json:"dataUsedThisMonthBytes"`
}

type Internet struct {
	Path           string `json:"path"` // broadband | sim | none
	RelayConnected bool   `json:"relayConnected"`
	SIM            SIM    `json:"sim"`
}

type Power struct {
	Source         string `json:"source"` // mains | battery
	BatteryPercent int    `json:"batteryPercent"`
	MinutesLeft    *int   `json:"minutesLeft"`
}

type StorageSummary struct {
	TotalBytes int64 `json:"totalBytes"`
	UsedBytes  int64 `json:"usedBytes"`
}

type Hub struct {
	ID          string         `json:"id"`
	Name        string         `json:"name"`
	APIVersion  int            `json:"apiVersion"`
	Firmware    string         `json:"firmware"`
	Timezone    string         `json:"timezone"`
	Features    Features       `json:"features"`
	Limits      Limits         `json:"limits"`
	Mode        string         `json:"mode"`
	Internet    Internet       `json:"internet"`
	Power       Power          `json:"power"`
	Storage     StorageSummary `json:"storage"`
	CameraCount int            `json:"cameraCount"`
}

type HomeKeyEntry struct {
	KeyID string `json:"keyId"`
	Key   []byte `json:"key"` // base64 in JSON
}

type HomeKeyResponse struct {
	KeyID    string         `json:"keyId"`
	Key      []byte         `json:"key"`
	Previous []HomeKeyEntry `json:"previous"`
}

type Battery struct {
	OnBattery bool `json:"onBattery"`
	Percent   int  `json:"percent"`
}

type WiFiLink struct {
	RSSI    int    `json:"rssi"`
	Quality string `json:"quality"` // good | fair | poor
}

type Camera struct {
	ID          string     `json:"id"`
	Name        string     `json:"name"`
	Place       string     `json:"place"`
	PlaceLabel  *string    `json:"placeLabel"`
	SetupState  string     `json:"setupState"`
	SetupError  *string    `json:"setupError"`
	Online      bool       `json:"online"`
	LastSeenAt  *time.Time `json:"lastSeenAt"`
	Armed       bool       `json:"armed"`
	NightVision bool       `json:"nightVision"`
	// Privacy: turned off from the app. No video, snapshots, recording or alerts.
	Privacy bool `json:"privacy"`
	// Sound is set while the speaker plays a siren or message; Talking while someone talks.
	Sound          *Sound     `json:"sound"`
	Talking        bool       `json:"talking"`
	Battery        Battery    `json:"battery"`
	WiFi           WiFiLink   `json:"wifi"`
	Firmware       string     `json:"firmware"`
	LastSnapshotAt *time.Time `json:"lastSnapshotAt"`
}

type Window struct {
	Days  []string `json:"days"`
	Start string   `json:"start"`
	End   string   `json:"end"`
}

type Schedule struct {
	Enabled bool     `json:"enabled"`
	Windows []Window `json:"windows"`
}

type Alerts struct {
	Enabled     bool     `json:"enabled"`
	Sensitivity string   `json:"sensitivity"`
	Schedule    Schedule `json:"schedule"`
	Zones       []Zone   `json:"zones"`
}

// Zone is an area drawn on the camera picture (section 7.2). Points are fractions of the
// picture's width and height, clockwise or not.
type Zone struct {
	ID     string       `json:"id"`
	Name   string       `json:"name"`
	Kind   string       `json:"kind"` // alert | ignore
	Points [][2]float64 `json:"points"`
}

type ModeList struct {
	CameraIDs []string `json:"cameraIds"`
}

type Modes struct {
	Home  ModeList `json:"home"`
	Away  ModeList `json:"away"`
	Night ModeList `json:"night"`
}

// Get returns the list for a mode name.
func (m *Modes) Get(mode string) *ModeList {
	switch mode {
	case "home":
		return &m.Home
	case "away":
		return &m.Away
	case "night":
		return &m.Night
	}
	return nil
}

type QuietHours struct {
	Enabled bool   `json:"enabled"`
	Start   string `json:"start"`
	End     string `json:"end"`
}

type NotificationPrefs struct {
	Types      map[string]bool `json:"types"`
	QuietHours QuietHours      `json:"quietHours"`
	// Labels: which recognised things alert (person, vehicle, animal). Missing means yes.
	Labels map[string]bool `json:"labels"`
	// Critical: security alerts while Away or Night sound through silent mode (iPhone, Phase 3).
	Critical bool `json:"critical"`
}

// Labels the hub may recognise (Phase 3); features.labels says which this hub can.
var Labels = []string{"person", "vehicle", "animal"}

// NotificationTypes are the user-switchable types (section 7.3).
var NotificationTypes = []string{"motion", "person", "tamper", "camera_offline", "camera_battery_low",
	"hub_on_battery", "hub_internet_lost", "storage_low", "sim_data_high", "everyone_left", "auto_mode"}

// SIMSettings: the member's data plan, for the SIM data meter (section 7.9).
type SIMSettings struct {
	LimitBytes  *int64 `json:"limitBytes"`
	WarnPercent int    `json:"warnPercent"`
	ResetDay    int    `json:"resetDay"`
}

type DayBytes struct {
	Date  string `json:"date"`
	Bytes int64  `json:"bytes"`
}

type SIMUsage struct {
	PeriodStart string           `json:"periodStart"`
	PeriodEnd   string           `json:"periodEnd"`
	UsedBytes   int64            `json:"usedBytes"`
	LimitBytes  *int64           `json:"limitBytes"`
	WarnPercent int              `json:"warnPercent"`
	ResetDay    int              `json:"resetDay"`
	Daily       []DayBytes       `json:"daily"`
	ByUse       map[string]int64 `json:"byUse"`
}

func DefaultNotificationPrefs() NotificationPrefs {
	t := map[string]bool{}
	for _, n := range NotificationTypes {
		t[n] = true
	}
	return NotificationPrefs{Types: t, QuietHours: QuietHours{Enabled: false, Start: "23:00", End: "06:00"},
		Labels: map[string]bool{"person": true, "vehicle": true, "animal": false}}
}

type Snooze struct {
	CameraID     string    `json:"cameraId"`
	SnoozedUntil time.Time `json:"snoozedUntil"`
}

type Clip struct {
	Available bool  `json:"available"`
	DurationS int   `json:"durationS"`
	SizeBytes int64 `json:"sizeBytes"`
}

type Event struct {
	ID            string     `json:"id"`
	Seq           int64      `json:"seq"`
	CameraID      *string    `json:"cameraId"`
	CameraRemoved bool       `json:"cameraRemoved"`
	Type          string     `json:"type"`
	Labels        []string   `json:"labels"`
	StartedAt     time.Time  `json:"startedAt"`
	EndedAt       *time.Time `json:"endedAt"`
	ModeAtEvent   string     `json:"modeAtEvent"`
	Alerted       bool       `json:"alerted"`
	BackedUp      bool       `json:"backedUp"` // an encrypted copy is in the cloud (section 7.13)
	Important     bool       `json:"important"`
	Thumbnail     bool       `json:"thumbnail"`
	Clip          Clip       `json:"clip"`
}

type Retention struct {
	EstimatedDays *int       `json:"estimatedDays"`
	Basis         string     `json:"basis"`
	OldestClipAt  *time.Time `json:"oldestClipAt"`
}

type StoragePolicy struct {
	CleanupAtPercent int `json:"cleanupAtPercent"`
	CleanupToPercent int `json:"cleanupToPercent"`
}

type Storage struct {
	TotalBytes          int64         `json:"totalBytes"`
	UsedBytes           int64         `json:"usedBytes"`
	ImportantBytes      int64         `json:"importantBytes"`
	ImportantLimitBytes int64         `json:"importantLimitBytes"`
	CardHealth          string        `json:"cardHealth"`
	Retention           Retention     `json:"retention"`
	Policy              StoragePolicy `json:"policy"`
}

type LiveRequest struct {
	Transport string `json:"transport"`
	Quality   string `json:"quality"`
	SDPOffer  string `json:"sdpOffer,omitempty"`
	// Audio adds sound both ways (WebRTC only): the camera's microphone to the phone, and the
	// phone's microphone to the camera's speaker while this session holds the talk turn.
	Audio bool `json:"audio,omitempty"`
}

// Sound is what the camera's speaker is playing (section 7.2a).
type Sound struct {
	Sound     string    `json:"sound"` // siren | message
	MessageID *string   `json:"messageId"`
	Until     time.Time `json:"until"`
	StartedBy string    `json:"startedBy"`
}

// BackupSettings: cloud backup of important clips (section 7.13).
type BackupSettings struct {
	Enabled    bool  `json:"enabled"`
	Full       bool  `json:"full"`
	Clips      int   `json:"clips"`
	UsedBytes  int64 `json:"usedBytes"`
	LimitBytes int64 `json:"limitBytes"`
}

// SMS fallback (section 7.11).
type SMSNumber struct {
	Name  string `json:"name"`
	Phone string `json:"phone"`
}

type SMSSettings struct {
	Enabled   bool        `json:"enabled"`
	Numbers   []SMSNumber `json:"numbers"`
	DailyCap  int         `json:"dailyCap"`
	SentToday int         `json:"sentToday"`
}

type SMSRecord struct {
	At   time.Time `json:"at"`
	Kind string    `json:"kind"`
	To   string    `json:"to"`
	Text string    `json:"text"`
}

// FirmwareVersion is an update that can be installed (section 7.10).
type FirmwareVersion struct {
	Version   string `json:"version"`
	Notes     string `json:"notes"`
	SizeBytes int64  `json:"sizeBytes"`
}

type UpdateTarget struct {
	Target    string           `json:"target"` // "hub" or a camera ID
	Name      string           `json:"name,omitempty"`
	Current   string           `json:"current"`
	Available *FirmwareVersion `json:"available"`
}

// Updates is the update state; it is also the data of update.progress messages.
type Updates struct {
	State   string         `json:"state"` // idle | downloading | installing | restarting | done | failed
	Current *string        `json:"current"`
	Percent int            `json:"percent"`
	Queue   []string       `json:"queue,omitempty"`
	Done    int            `json:"done"`
	Error   *string        `json:"error"`
	Targets []UpdateTarget `json:"targets"`
}

// Activity is one line of the hub's activity log (section 7.8).
type Activity struct {
	ID       string            `json:"id"`
	At       time.Time         `json:"at"`
	Kind     string            `json:"kind"`
	UID      string            `json:"uid"`
	CameraID *string           `json:"cameraId"`
	Detail   map[string]string `json:"detail,omitempty"`
}

// SpokenMessage is a recorded message kept on the hub, played on a camera's speaker.
type SpokenMessage struct {
	ID        string    `json:"id"`
	Name      string    `json:"name"`
	DurationS float64   `json:"durationS"`
	SizeBytes int       `json:"sizeBytes"`
	CreatedAt time.Time `json:"createdAt"`
}

type LiveSession struct {
	SessionID          string  `json:"sessionId"`
	CameraID           string  `json:"cameraId"`
	Transport          string  `json:"transport"`
	Quality            string  `json:"quality"`
	EstKbps            int     `json:"estKbps"`
	HeartbeatIntervalS int     `json:"heartbeatIntervalS"`
	IdleTimeoutS       int     `json:"idleTimeoutS"`
	SDPAnswer          *string `json:"sdpAnswer"`
	MJPEGURL           *string `json:"mjpegUrl"`
	NightVision        bool    `json:"nightVision"`
}

// Message is a real-time channel message (section 7.7).
type Message struct {
	Type string    `json:"type"`
	Seq  int64     `json:"seq,omitempty"`
	At   time.Time `json:"at"`
	Data any       `json:"data,omitempty"`
}

// ---- Setup (section 4.3) ----

type SetupHelloRequest struct {
	ClientNonce []byte `json:"clientNonce"`
}

type SetupHelloResponse struct {
	SetupID    string `json:"setupId"`
	HubID      string `json:"hubId"`
	HubNonce   []byte `json:"hubNonce"`
	CertSHA256 string `json:"certSha256"`
	APIVersion int    `json:"apiVersion"`
	BLE        bool   `json:"ble"`
	Proof      []byte `json:"proof"`
}

type SetupAuthRequest struct {
	SetupID string `json:"setupId"`
	Proof   []byte `json:"proof"`
}

type WiFiNetwork struct {
	SSID   string `json:"ssid"`
	RSSI   int    `json:"rssi"`
	Secure bool   `json:"secure"`
	Band   string `json:"band"`
}

type SetupWiFiRequest struct {
	SetupID  string `json:"setupId"`
	SSID     string `json:"ssid"`
	Password string `json:"password"`
	Hidden   bool   `json:"hidden"`
}

type SetupStatus struct {
	State        string  `json:"state"`
	Detail       *string `json:"detail"`
	InternetPath *string `json:"internetPath"`
	SetupNonce   []byte  `json:"setupNonce"`
}

// ---- Relay ↔ hub control link (section 6) ----

type Member struct {
	UID              string `json:"uid"`
	Role             string `json:"role"`
	TokensValidAfter int64  `json:"tokensValidAfter"`
}

// Control is the envelope for every control-link message. Only the fields used by
// a given type are set.
type Control struct {
	Type string `json:"type"`
	ID   string `json:"id,omitempty"`

	// hello
	HubID      string `json:"hubId,omitempty"`
	PublicKey  []byte `json:"publicKey,omitempty"`
	TS         int64  `json:"ts,omitempty"`
	Sig        []byte `json:"sig,omitempty"`
	Firmware   string `json:"firmware,omitempty"`
	CertSHA256 string `json:"certSha256,omitempty"`
	Claimed    *bool  `json:"claimed,omitempty"`

	// welcome
	JWKS           *JWKS        `json:"jwks,omitempty"`
	Turn           *TurnServers `json:"turn,omitempty"`
	Members        []Member     `json:"members,omitempty"`
	PendingRelease bool         `json:"pendingRelease,omitempty"`

	// claim.verify / claim.result
	UID        string `json:"uid,omitempty"`
	ClaimCode  string `json:"claimCode,omitempty"`
	SetupNonce []byte `json:"setupNonce,omitempty"`
	OK         *bool  `json:"ok,omitempty"`
	Error      string `json:"error,omitempty"`

	// revoke
	SID    string `json:"sid,omitempty"`
	Before int64  `json:"before,omitempty"`

	// stream.open
	StreamID string `json:"streamId,omitempty"`

	// release
	ForgetWiFi bool `json:"forgetWifi,omitempty"`

	// notify
	Recipients  []string          `json:"recipients,omitempty"`
	Priority    string            `json:"priority,omitempty"`
	CollapseKey string            `json:"collapseKey,omitempty"`
	Data        map[string]string `json:"data,omitempty"`
	Blob        []byte            `json:"blob,omitempty"`
	Sent        *int              `json:"sent,omitempty"`
	Failed      *int              `json:"failed,omitempty"`

	// status
	Name string `json:"name,omitempty"`

	// backup.* (section 5.6)
	EventID   string `json:"eventId,omitempty"`
	KeyID     string `json:"keyId,omitempty"`
	SizeBytes int64  `json:"sizeBytes,omitempty"`
	URL       string `json:"url,omitempty"`

	// presence (section 7.12)
	DeviceID string `json:"deviceId,omitempty"`
	State    string `json:"state,omitempty"` // home | away | off
}

// AutoArm is arming by location (section 7.12).
type AutoArm struct {
	Enabled           bool      `json:"enabled"`
	DisarmOnArrival   bool      `json:"disarmOnArrival"`
	ConfirmationsLeft int       `json:"confirmationsLeft"`
	Phones            int       `json:"phones"` // phones taking part
	AskedAt           time.Time `json:"askedAt"`
	AutoSet           bool      `json:"autoSet"` // the current Away was set by this feature
}

type JWK struct {
	Kty string `json:"kty"`
	Crv string `json:"crv"`
	X   string `json:"x"`
	Y   string `json:"y"`
	Kid string `json:"kid"`
	Alg string `json:"alg"`
	Use string `json:"use"`
}

type JWKS struct {
	Keys []JWK `json:"keys"`
}

type ICEServer struct {
	URLs       []string `json:"urls"`
	Username   string   `json:"username,omitempty"`
	Credential string   `json:"credential,omitempty"`
}

type TurnServers struct {
	ICEServers []ICEServer `json:"iceServers"`
	TTLS       int         `json:"ttlS"`
}

// HubAuthHeader is the value (JSON, then base64) of X-Hub-Auth on stream dials.
type HubAuthHeader struct {
	HubID string `json:"hubId"`
	TS    int64  `json:"ts"`
	Sig   []byte `json:"sig"`
}
