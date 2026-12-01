package relay

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"

	"golang.org/x/oauth2/google"
)

// fcmSender sends data messages through the FCM HTTP v1 API. Optional: only used
// when the mock is started with a Firebase service-account file, so real phones
// can receive pushes during device testing.
type fcmSender struct {
	project string
	client  *http.Client
}

func newFCMSender(credFile string) (*fcmSender, error) {
	raw, err := os.ReadFile(credFile)
	if err != nil {
		return nil, err
	}
	creds, err := google.CredentialsFromJSON(context.Background(), raw, "https://www.googleapis.com/auth/firebase.messaging")
	if err != nil {
		return nil, err
	}
	var meta struct {
		ProjectID string `json:"project_id"`
	}
	_ = json.Unmarshal(raw, &meta)
	if meta.ProjectID == "" {
		return nil, fmt.Errorf("fcm: %s has no project_id", credFile)
	}
	return &fcmSender{project: meta.ProjectID, client: &http.Client{Transport: &oauth2Transport{creds: creds}}}, nil
}

func (f *fcmSender) send(ctx context.Context, token string, data map[string]string) error {
	// Visible fallback text reveals nothing; the app replaces it after decrypting (section 7.3).
	aps := map[string]any{
		"mutable-content": 1, "sound": "default",
		"alert": map[string]string{"title": "Sconce", "body": "New activity at home"},
	}
	if data["critical"] == "1" {
		// Needs Apple's critical-alerts entitlement in the app; ignored by phones without it.
		aps["interruption-level"] = "critical"
		aps["sound"] = map[string]any{"critical": 1, "name": "default", "volume": 1.0}
	}
	msg := map[string]any{"message": map[string]any{
		"token":   token,
		"data":    data,
		"android": map[string]any{"priority": "high"},
		"apns": map[string]any{
			"headers": map[string]string{"apns-priority": "10", "apns-push-type": "alert"},
			"payload": map[string]any{"aps": aps},
		},
	}}
	body, _ := json.Marshal(msg)
	url := fmt.Sprintf("https://fcm.googleapis.com/v1/projects/%s/messages:send", f.project)
	req, _ := http.NewRequestWithContext(ctx, "POST", url, bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	res, err := f.client.Do(req)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	if res.StatusCode/100 != 2 {
		b, _ := io.ReadAll(io.LimitReader(res.Body, 2048))
		return fmt.Errorf("fcm: %s: %s", res.Status, b)
	}
	return nil
}

type oauth2Transport struct{ creds *google.Credentials }

func (t *oauth2Transport) RoundTrip(req *http.Request) (*http.Response, error) {
	tok, err := t.creds.TokenSource.Token()
	if err != nil {
		return nil, err
	}
	req = req.Clone(req.Context())
	tok.SetAuthHeader(req)
	return http.DefaultTransport.RoundTrip(req)
}
