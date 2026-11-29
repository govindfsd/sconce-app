# Mock hub and relay

One Go program that stands in for the Sconce hub and the relay service, so the app can be
built and tested with no hardware and no cloud. It implements `docs/api-contract.md`.

What it does:

* **Hub API** over HTTPS with a self-signed, pinned certificate (`:8443`), on the LAN and
  through relay tunnels. Found by mDNS as `_sconce._tcp`.
* **Setup** over the temporary-Wi-Fi path (`/setup/v1/*`), with the claim-code handshake,
  fake Wi-Fi networks and step-by-step progress. (Bluetooth can't be mocked here; the BLE
  path carries the same messages.)
* **Relay** (`:8080`): claim, members, invites, hub tokens, TURN credentials, tunnel, push
  fan-out, the "hub offline" alert.
* **Video:** a looping test pattern as MJPEG (local) and H.264 over WebRTC (local or remote),
  at three qualities. Snapshots, event thumbnails and a sample MP4 clip.
* **Events** on a timer (every 2 minutes by default) and on demand, with alert rules applied
  and encrypted pushes sent.
* **Debug page** (`:8099/debug`): QR codes to scan with a real phone, and buttons to raise
  events, cut mains power, drop broadband, take a camera offline, factory reset.

## Run it

Needs Go 1.24 or newer (it downloads the toolchain it needs on first build).

```bash
cd mock_hub
```

```bash
go run .
```

Open the debug page it prints (for example `http://192.168.1.20:8099/debug`). State lives in
`./data`; delete it, or press **Factory reset**, to start over.

Useful flags (`go run . -h` lists all):

| flag | default | use |
|---|---|---|
| `-event-interval` | `2m` | `0` for no timed events |
| `-person` | `false` | pretend the hub can tell people from other movement |
| `-public-host` | first LAN IP | address phones use to reach this machine |
| `-ice` | Google STUN | STUN/TURN URLs handed to the app; empty for LAN only |
| `-firebase-emulator` | `false` | accept Firebase Auth emulator tokens |
| `-firebase-project` | | verify real Firebase ID tokens for this project |
| `-fcm-credentials` | | service-account JSON, to send real pushes to phones |
| `-setup-step-delay`, `-adopt-delay` | `1s`, `3s` | make setup faster or slower |

## Signing in without Firebase

The relay accepts dev tokens as `Authorization: Bearer dev:<uid>:<email>` (add
`:unverified` to act as an account whose email is not verified). Real Firebase tokens work
with `-firebase-project`, and emulator tokens with `-firebase-emulator`.

## Pushes without Firebase

Every push the relay would send through FCM is also delivered on
`GET /v1/dev/push-stream` (a WebSocket, signed-in user only) and listed at
`http://<host>:8099/debug/relay/pushes`. The app's dev build listens on the push stream, so
notifications work end to end on a simulator.

## Things the mock does on purpose

| to test | do this |
|---|---|
| wrong Wi-Fi password | password `wrongpass` |
| Wi-Fi without internet | network `NoInternet` |
| network not found | type a network name that isn't listed, not hidden |
| wrong camera code | change the `k=` value in the camera QR |
| hub full | add a fourth camera (limit 3) |
| too many live views | open a third (limit 2): `STREAM_BUSY` |
| MJPEG through the relay | refused: `TRANSPORT_NOT_ALLOWED` |
| missed heartbeats | live view ends after 15 s: `live.ended` with `idle` |

Every mock camera shows the same test pattern. Night vision follows the clock in India
(on from 18:30 to 06:15) unless you set it on the debug page.

## Tests

```bash
go test ./...
```

* `internal/rules` checks the arming and notification rules against
  `contract/fixtures/rules_cases.json`, the same vectors the app's tests will use.
* `internal/e2e` runs the whole contract the way the app will: setup handshake and proofs,
  claim (and its refusals), pinned TLS locally and through the tunnel, real-time channel,
  camera adoption, an event with its push decrypted and thumbnail fetched, events and clip
  ranges, alert settings taking effect, MJPEG and WebRTC live view, the stream limit,
  inviting and removing a viewer (access ends in seconds and the home key rotates), and
  signing out everywhere. Add `-short` to skip the 16-second idle test.

## Media

`internal/assets/media` holds the sample video (about 4 MB, committed). Regenerate it with
`tools/make-assets.sh` (needs ffmpeg with libx264).

## Not mocked

Bluetooth setup, the camera↔hub protocol, real TURN relaying, SMS, firmware updates and
anything from Phase 2. The relay keeps everything in one JSON file. It is a development
tool, not the production relay.
