package relay

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"time"

	"sconce.dev/mockhub/internal/api"
)

// ObjectStore keeps encrypted clip backups (section 5.6). The relay only hands out short-lived
// signed URLs: the hub uploads and the phone downloads directly, and both only ever see
// ciphertext sealed with the home key.
type ObjectStore interface {
	PresignPut(key string, ttl time.Duration) string
	PresignGet(key string, ttl time.Duration) string
	Delete(key string) error
}

// ---- Cloudflare R2 (S3 API, signature version 4, region "auto") ----

type S3Presigner struct {
	Endpoint  string // https://<account>.r2.cloudflarestorage.com
	Region    string // "auto" for R2
	Bucket    string
	AccessKey string
	SecretKey string
	now       func() time.Time
}

func NewR2Store(account, bucket, keyID, secret string) *S3Presigner {
	return &S3Presigner{Endpoint: "https://" + account + ".r2.cloudflarestorage.com", Region: "auto", Bucket: bucket, AccessKey: keyID, SecretKey: secret}
}

func s3Escape(s string) string {
	return strings.ReplaceAll(url.QueryEscape(s), "+", "%20")
}

// Presign returns a query-signed URL (path style) for method on key.
func (s *S3Presigner) Presign(method, key string, ttl time.Duration) string {
	now := time.Now().UTC()
	if s.now != nil {
		now = s.now().UTC()
	}
	u, _ := url.Parse(s.Endpoint)
	date, stamp := now.Format("20060102"), now.Format("20060102T150405Z")
	scope := date + "/" + s.Region + "/s3/aws4_request"
	path := "/" + strings.ReplaceAll(s3Escape(key), "%2F", "/")
	if s.Bucket != "" { // path style (R2); empty means the bucket is in the host name
		path = "/" + s.Bucket + path
	}
	q := map[string]string{
		"X-Amz-Algorithm":     "AWS4-HMAC-SHA256",
		"X-Amz-Credential":    s.AccessKey + "/" + scope,
		"X-Amz-Date":          stamp,
		"X-Amz-Expires":       strconv.Itoa(int(ttl.Seconds())),
		"X-Amz-SignedHeaders": "host",
	}
	keys := make([]string, 0, len(q))
	for k := range q {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	var qs []string
	for _, k := range keys {
		qs = append(qs, s3Escape(k)+"="+s3Escape(q[k]))
	}
	query := strings.Join(qs, "&")
	canonical := strings.Join([]string{method, path, query, "host:" + u.Host + "\n", "host", "UNSIGNED-PAYLOAD"}, "\n")
	h := sha256.Sum256([]byte(canonical))
	toSign := "AWS4-HMAC-SHA256\n" + stamp + "\n" + scope + "\n" + hex.EncodeToString(h[:])
	mac := func(k []byte, d string) []byte { m := hmac.New(sha256.New, k); m.Write([]byte(d)); return m.Sum(nil) }
	kSign := mac(mac(mac(mac([]byte("AWS4"+s.SecretKey), date), s.Region), "s3"), "aws4_request")
	sig := hex.EncodeToString(mac(kSign, toSign))
	return u.Scheme + "://" + u.Host + path + "?" + query + "&X-Amz-Signature=" + sig
}

func (s *S3Presigner) PresignPut(key string, ttl time.Duration) string {
	return s.Presign("PUT", key, ttl)
}
func (s *S3Presigner) PresignGet(key string, ttl time.Duration) string {
	return s.Presign("GET", key, ttl)
}
func (s *S3Presigner) Delete(key string) error {
	req, _ := http.NewRequest("DELETE", s.Presign("DELETE", key, time.Minute), nil)
	res, err := http.DefaultClient.Do(req)
	if err != nil {
		return err
	}
	res.Body.Close()
	if res.StatusCode >= 300 && res.StatusCode != 404 {
		return fmt.Errorf("r2 delete: %s", res.Status)
	}
	return nil
}

// ---- Stand-in for development: files under the relay's data folder ----

type localStore struct {
	dir    string
	base   string // relay public URL
	secret []byte
}

func (l *localStore) sign(method, key string, exp int64) string {
	m := hmac.New(sha256.New, l.secret)
	fmt.Fprintf(m, "%s\n%s\n%d", method, key, exp)
	return hex.EncodeToString(m.Sum(nil))
}

func (l *localStore) url(method, key string, ttl time.Duration) string {
	exp := time.Now().Add(ttl).Unix()
	return fmt.Sprintf("%s/v1/store/%s?exp=%d&sig=%s", l.base, url.PathEscape(key), exp, l.sign(method, key, exp))
}

func (l *localStore) PresignPut(key string, ttl time.Duration) string { return l.url("PUT", key, ttl) }
func (l *localStore) PresignGet(key string, ttl time.Duration) string { return l.url("GET", key, ttl) }
func (l *localStore) Delete(key string) error {
	err := os.Remove(filepath.Join(l.dir, filepath.Clean("/"+key)))
	if os.IsNotExist(err) {
		return nil
	}
	return err
}

// serve answers the signed URLs (stand-in only).
func (l *localStore) serve(w http.ResponseWriter, r *http.Request) error {
	key := r.PathValue("key")
	if k, err := url.PathUnescape(key); err == nil {
		key = k
	}
	exp, _ := strconv.ParseInt(r.URL.Query().Get("exp"), 10, 64)
	if exp < time.Now().Unix() || !hmac.Equal([]byte(r.URL.Query().Get("sig")), []byte(l.sign(r.Method, key, exp))) {
		return api.Err(403, "FORBIDDEN", "Bad or expired link.")
	}
	path := filepath.Join(l.dir, filepath.Clean("/"+key))
	switch r.Method {
	case "PUT":
		if err := os.MkdirAll(filepath.Dir(path), 0o700); err != nil {
			return err
		}
		data, err := io.ReadAll(io.LimitReader(r.Body, 50<<20))
		if err != nil {
			return err
		}
		if err := os.WriteFile(path, data, 0o600); err != nil {
			return err
		}
		w.WriteHeader(200)
	default:
		data, err := os.ReadFile(path)
		if err != nil {
			return api.NotFound()
		}
		w.Header().Set("Content-Type", "application/octet-stream")
		_, _ = w.Write(data)
	}
	return nil
}
