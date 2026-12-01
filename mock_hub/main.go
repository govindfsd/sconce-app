// Command mockhub runs the Sconce mock hub and mock relay in one process, so the app
// can be developed and tested with no hardware. See README.md.
package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"net"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"strings"
	"syscall"
	"time"

	"sconce.dev/mockhub/internal/hub"
	"sconce.dev/mockhub/internal/relay"
)

func main() {
	var (
		data         = flag.String("data", "./data", "directory for hub and relay state")
		seed         = flag.String("seed", "dev", "seed for the hub ID, claim code and camera keys (keep it stable)")
		hubID        = flag.String("hub-id", "HUB-DEV001", "hub ID")
		hubAddr      = flag.String("hub-addr", ":8443", "hub HTTPS address (the LAN API)")
		relayAddr    = flag.String("relay-addr", ":8080", "relay HTTP address")
		debugAddr    = flag.String("debug-addr", ":8099", "debug page and controls (plain HTTP)")
		publicHost   = flag.String("public-host", "", "host or IP phones use to reach this machine (default: first LAN IP)")
		mdns         = flag.Bool("mdns", true, "advertise the hub with mDNS")
		events       = flag.Duration("event-interval", 2*time.Minute, "raise a motion event this often (0 = never)")
		person       = flag.Bool("person", false, "pretend the hub can tell people from other movement")
		r2Account    = flag.String("r2-account", "", "Cloudflare account ID: keep clip backups in R2 (secret in R2_SECRET_ACCESS_KEY)")
		r2Bucket     = flag.String("r2-bucket", "sconce-backups", "R2 bucket for clip backups")
		r2KeyID      = flag.String("r2-key-id", "", "R2 access key ID")
		labels       = flag.String("labels", "person,vehicle,animal", "what the hub pretends to recognise in movement (empty = nothing)")
		ble          = flag.Bool("ble", true, "report Bluetooth setup as available")
		maxCams      = flag.Int("max-cameras", 3, "cameras per hub")
		maxLive      = flag.Int("max-live", 2, "live views at once")
		turn         = flag.String("ice", "stun:stun.l.google.com:19302", "comma-separated STUN/TURN URLs handed out by the relay (empty = LAN only)")
		turnSecret   = flag.String("turn-secret", "mock-turn-secret", "coturn REST shared secret")
		emulator     = flag.Bool("firebase-emulator", false, "accept Firebase Auth emulator tokens")
		project      = flag.String("firebase-project", "", "verify real Firebase ID tokens for this project")
		fcm          = flag.String("fcm-credentials", "", "Firebase service-account JSON; send real pushes through FCM")
		offlineAfter = flag.Duration("hub-offline-after", 3*time.Minute, "tell members the hub is offline after this long")
		stepDelay    = flag.Duration("setup-step-delay", time.Second, "delay between fake Wi-Fi setup steps")
		adoptDelay   = flag.Duration("adopt-delay", 3*time.Second, "time a camera takes to join after adoption")
	)
	flag.Parse()
	log.SetFlags(log.Ltime)

	host := *publicHost
	if host == "" {
		host = lanIP()
	}
	_, relayPort, _ := net.SplitHostPort(*relayAddr)
	relayPublic := fmt.Sprintf("http://%s:%s", host, relayPort)

	var ice []string
	if *turn != "" {
		ice = strings.Split(*turn, ",")
	}
	rl, err := relay.New(relay.Config{
		DataDir: filepath.Join(*data, "relay"), PublicURL: relayPublic, TurnURLs: ice, TurnSecret: *turnSecret,
		FirebaseEmulator: *emulator, FirebaseProject: *project, FCMCredentials: *fcm, HubOfflineAfter: *offlineAfter,
		// The secret comes from the environment, never a flag (it would land in shell history).
		R2Account: *r2Account, R2Bucket: *r2Bucket, R2KeyID: *r2KeyID, R2Secret: os.Getenv("R2_SECRET_ACCESS_KEY"),
	})
	if err != nil {
		log.Fatalf("relay: %v", err)
	}
	h, err := hub.New(hub.Config{
		DataDir: filepath.Join(*data, "hub"), Seed: *seed, HubID: *hubID, ListenAddr: *hubAddr,
		RelayURL: "ws://127.0.0.1:" + relayPort, MDNS: *mdns, EventInterval: *events, Person: *person, Labels: splitList(*labels), BLE: *ble,
		MaxCameras: *maxCams, MaxLiveSessions: *maxLive, SetupStepDelay: *stepDelay, AdoptDelay: *adoptDelay,
	})
	if err != nil {
		log.Fatalf("hub: %v", err)
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	relaySrv := &http.Server{Addr: *relayAddr, Handler: rl.Handler()}
	go func() {
		if err := relaySrv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("relay: %v", err)
		}
	}()
	dbg := http.NewServeMux()
	dbg.Handle("/debug/relay/", rl.DebugHandler())
	dbg.Handle("/debug", h.DebugHandler())
	dbg.Handle("/debug/", h.DebugHandler())
	dbg.Handle("/", http.RedirectHandler("/debug", http.StatusFound))
	debugSrv := &http.Server{Addr: *debugAddr, Handler: dbg}
	go func() {
		if err := debugSrv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("debug: %v", err)
		}
	}()

	_, debugPort, _ := net.SplitHostPort(*debugAddr)
	_, hubPort, _ := net.SplitHostPort(*hubAddr)
	fmt.Printf(`
Sconce mock hub
  hub API     https://%[1]s:%[2]s/api/v1   (self-signed; pin %[3]s)
  relay       %[4]s/v1
  debug page  http://%[1]s:%[5]s/debug    (QR codes and buttons)
  hub QR      %[6]s

`, host, hubPort, h.CertSHA256()[:16]+"…", relayPublic, debugPort, h.QR())

	if err := h.Run(ctx); err != nil {
		log.Fatalf("hub: %v", err)
	}
	sctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	_ = relaySrv.Shutdown(sctx)
	_ = debugSrv.Shutdown(sctx)
}

// lanIP returns the first non-loopback IPv4 address, or localhost.
func lanIP() string {
	addrs, err := net.InterfaceAddrs()
	if err == nil {
		for _, a := range addrs {
			if ip, ok := a.(*net.IPNet); ok && !ip.IP.IsLoopback() && ip.IP.To4() != nil {
				return ip.IP.String()
			}
		}
	}
	return "localhost"
}

func splitList(s string) []string {
	out := []string{}
	for _, x := range strings.Split(s, ",") {
		if x = strings.TrimSpace(x); x != "" {
			out = append(out, x)
		}
	}
	return out
}
