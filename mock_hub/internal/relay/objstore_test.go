package relay

import (
	"strings"
	"testing"
	"time"
)

// AWS's published presigned-URL example (S3 docs, "Authenticating Requests: Using Query
// Parameters"): the R2 presigner must produce the same signature.
func TestPresignMatchesAWSExample(t *testing.T) {
	s := &S3Presigner{Endpoint: "https://examplebucket.s3.amazonaws.com", Region: "us-east-1", Bucket: "",
		AccessKey: "AKIAIOSFODNN7EXAMPLE", SecretKey: "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
		now: func() time.Time { return time.Date(2013, 5, 24, 0, 0, 0, 0, time.UTC) }}
	got := s.Presign("GET", "test.txt", 86400*time.Second)
	const want = "aeeed9bbccd4d02ee5c0109b86d86835f995330da4c265957d157751f604d404"
	if !strings.HasSuffix(got, "X-Amz-Signature="+want) {
		t.Fatalf("signature mismatch:\n%s", got)
	}
}
