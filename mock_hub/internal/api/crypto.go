package api

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base32"
	"encoding/hex"
	"errors"
	"fmt"
	"io"

	"golang.org/x/crypto/hkdf"
)

// B32 is RFC 4648 base32 without padding, as used in QR codes.
var B32 = base32.StdEncoding.WithPadding(base32.NoPadding)

// RandomCode returns 128 random bits as 26 base32 characters.
func RandomCode() string { return B32.EncodeToString(RandomBytes(16)) }

// RandomBytes returns n random bytes.
func RandomBytes(n int) []byte {
	b := make([]byte, n)
	if _, err := rand.Read(b); err != nil {
		panic(err)
	}
	return b
}

// RandomID returns prefix + 20 hex chars.
func RandomID(prefix string) string { return prefix + hex.EncodeToString(RandomBytes(10)) }

// DeriveClaimKey derives a key from the claim code (section 4.1).
func DeriveClaimKey(claimCode, hubID, info string, n int) []byte {
	r := hkdf.New(sha256.New, []byte(claimCode), []byte(hubID), []byte(info))
	out := make([]byte, n)
	if _, err := io.ReadFull(r, out); err != nil {
		panic(err)
	}
	return out
}

// SetupKey is K_setup.
func SetupKey(claimCode, hubID string) []byte {
	return DeriveClaimKey(claimCode, hubID, "sconce-setup-v1", 32)
}

// SoftAPPassword is the temporary Wi-Fi password derived from the claim code.
func SoftAPPassword(claimCode, hubID string) string {
	return B32.EncodeToString(DeriveClaimKey(claimCode, hubID, "sconce-softap-v1", 10))
}

// SoftAPSSID is the temporary Wi-Fi network name.
func SoftAPSSID(hubID string) string {
	if len(hubID) < 4 {
		return "Sconce-Setup-" + hubID
	}
	return "Sconce-Setup-" + hubID[len(hubID)-4:]
}

// SetupSessionKey is K_session, which seals Bluetooth setup frames after auth (section 4.2).
func SetupSessionKey(kSetup, clientNonce, hubNonce []byte) []byte {
	salt := append(append([]byte{}, clientNonce...), hubNonce...)
	r := hkdf.New(sha256.New, kSetup, salt, []byte("sconce-setup-session"))
	out := make([]byte, 32)
	if _, err := io.ReadFull(r, out); err != nil {
		panic(err)
	}
	return out
}

// MAC is HMAC-SHA256 over the concatenated parts.
func MAC(key []byte, parts ...[]byte) []byte {
	m := hmac.New(sha256.New, key)
	for _, p := range parts {
		m.Write(p)
	}
	return m.Sum(nil)
}

// HubSetupProof is the proof the hub returns from /setup/v1/hello.
func HubSetupProof(kSetup, clientNonce, hubNonce []byte, certSHA256 string) []byte {
	return MAC(kSetup, []byte("hub"), clientNonce, hubNonce, []byte(certSHA256))
}

// AppSetupProof is the proof the app sends to /setup/v1/auth.
func AppSetupProof(kSetup, hubNonce, clientNonce []byte) []byte {
	return MAC(kSetup, []byte("app"), hubNonce, clientNonce)
}

// Seal encrypts with AES-256-GCM and returns nonce(12) || ciphertext+tag.
func Seal(key, plaintext, aad []byte) []byte {
	block, err := aes.NewCipher(key)
	if err != nil {
		panic(err)
	}
	gcm, _ := cipher.NewGCM(block)
	nonce := RandomBytes(gcm.NonceSize())
	return gcm.Seal(nonce, nonce, plaintext, aad)
}

// Open reverses Seal.
func Open(key, sealed, aad []byte) ([]byte, error) {
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}
	gcm, _ := cipher.NewGCM(block)
	if len(sealed) < gcm.NonceSize() {
		return nil, errors.New("sealed data too short")
	}
	return gcm.Open(nil, sealed[:gcm.NonceSize()], sealed[gcm.NonceSize():], aad)
}

// CertSHA256 is the lowercase hex SHA-256 of a DER certificate.
func CertSHA256(der []byte) string {
	s := sha256.Sum256(der)
	return hex.EncodeToString(s[:])
}

// HubHelloMessage is what the hub signs to authenticate to the relay.
func HubHelloMessage(hubID string, ts int64) []byte {
	return []byte(fmt.Sprintf("sconce-hub-hello|%s|%d", hubID, ts))
}
