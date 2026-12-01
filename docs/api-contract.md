# Sconce hub and relay API contract

Version: **v1 draft 6** (2026-12-01). Status: proposal for the hub team.

This document covers the app↔hub API, the app↔relay API, the hub↔relay control link
and the pairing sequences. Camera↔hub traffic (firmware protocol) is out of scope.
The mock hub in `mock_hub/` implements this document; `contract/fixtures/` holds sample
payloads and rule test vectors that both the mock and the app test against.
If the mock and this document disagree, that is a bug in one of them.

Words: **must** is required for v1, **should** is recommended, **may** is optional.

---

## 1. Parts and paths

```
 Phone app ──local (same LAN)── HTTPS + WSS ─────────────────────────► Hub
     │                                                                  ▲
     └──remote── WSS tunnel ──► Relay ◄── WSS control link (outbound) ──┘
                   (bytes only; TLS runs app↔hub inside the tunnel)
 Live video remote: WebRTC (DTLS-SRTP) app↔hub, ICE via STUN, TURN fallback.
```

* **Hub API** – one HTTPS API on the hub, at `https://<hub>/api/v1`. Same API in both paths.
* **Local path** – the app finds the hub by mDNS and connects directly.
* **Remote path** – the app opens a WebSocket tunnel at the relay. The relay joins it
  to a stream the hub opened outward. The relay forwards raw bytes; the app runs TLS
  to the hub inside the tunnel and checks the pinned hub certificate. The relay never
  sees API requests, tokens, snapshots, clips or WebRTC signalling in the clear.
* **Relay API** – a small cloud service at `https://relay.<domain>/v1`: claiming, members,
  invites, hub tokens, TURN credentials, push fan-out. It is the source of truth for
  who may access which hub.
* **Identity** – Firebase Authentication. The relay accepts Firebase ID tokens. The hub
  never sees Firebase tokens; it accepts hub tokens minted by the relay.

### 1.1 Conventions

* JSON, UTF-8, `Content-Type: application/json`. Field names `camelCase`.
* Times are RFC 3339 with offset, e.g. `2026-11-29T21:04:11+05:30`. Durations are seconds
  (`…S` suffix). Sizes are bytes (`…Bytes`). Clock times of day are `"HH:MM"` in the
  hub's `timezone` (default `Asia/Kolkata`).
* IDs are opaque strings with a prefix (`hub_`, `cam_`, `evt_`, `live_`, `inv_`, `blob_`).
  The QR codes use short human IDs (`HUB-7Q3K9X`); the hub's `id` equals that value.
* Lists that can grow are paged: `?limit=` (max 100, default 50) and `?cursor=` (opaque).
  Response: `{"items":[…], "nextCursor": "…" | null}`. Newest first unless stated.
* Unknown fields must be ignored by both sides. New optional fields may be added in v1.
  Breaking changes go to `/api/v2`.
* Feature flags in `GET /hub` (`features`) tell the app what this hub can do. The app
  must hide what the hub does not support (for example person detection).

### 1.2 Errors

Every non-2xx response:

```json
{ "error": { "code": "STREAM_BUSY", "message": "Two live views are already open.", "retryAfterS": 20 } }
```

`message` is for logs and developers. The app shows its own localised text per `code`.

| HTTP | code | meaning |
|---|---|---|
| 400 | `VALIDATION` | bad or missing field; `error.field` names it |
| 400 | `CLAIM_CODE_INVALID` | claim code or setup nonce does not match |
| 400 | `ADOPTION_KEY_INVALID` | camera adoption key does not match (if the hub can check it at once) |
| 400 | `TRANSPORT_NOT_ALLOWED` | e.g. MJPEG requested through the relay |
| 401 | `UNAUTHENTICATED` | no token, bad signature, or revoked |
| 401 | `TOKEN_EXPIRED` | get a new token and retry once |
| 401 | `SETUP_PROOF_INVALID` | setup handshake proof wrong |
| 403 | `FORBIDDEN` | signed in, but this role may not do this |
| 403 | `EMAIL_NOT_VERIFIED` | verify email before claiming or accepting an invite |
| 403 | `RECENT_LOGIN_REQUIRED` | sign in again (account deletion) |
| 404 | `NOT_FOUND` | no such thing, **or not visible to this account** (never reveal which) |
| 404 | `SETUP_CLOSED` | setup endpoints are closed (hub already claimed) |
| 409 | `CONFLICT` | state changed; refetch |
| 409 | `HUB_ALREADY_OWNED` | hub has an owner; it must be released or reset first |
| 409 | `CAMERA_LIMIT` | hub has `limits.maxCameras` cameras |
| 409 | `IMPORTANT_LIMIT` | important clips would exceed their share of the card |
| 409 | `CAMERA_PRIVATE` | the camera is turned off for privacy (live, snapshot, record, sound) |
| 409 | `TALK_BUSY` | someone else is talking through this camera |
| 409 | `UPDATE_RUNNING` | a firmware update is already running |
| 429 | `SMS_LIMIT` | the hub already sent its 10 texts today |
| 503 | `NO_SIM_SIGNAL` | the hub's SIM has no signal |
| 409 | `MESSAGE_LIMIT` | the hub already keeps 6 recorded messages |
| 429 | `RATE_LIMITED` | wait `retryAfterS` |
| 501 | `UNSUPPORTED` | hub lacks this feature |
| 503 | `HUB_OFFLINE` | relay cannot reach the hub |
| 503 | `CAMERA_OFFLINE` | camera not connected to the hub |
| 503 | `STREAM_BUSY` | hub is at `limits.maxLiveSessions` |
| 507 | `STORAGE_FULL` | card full and cannot free space |
| 500 | `INTERNAL` | anything else |

---

## 2. Authentication and access

### 2.1 Tokens

1. The app signs in with Firebase and holds a Firebase ID token (1 h, refreshed by the SDK).
2. For each hub, the app calls `POST /v1/hubs/{hubId}/token` at the relay with the ID token.
   The relay checks the account is a member, that the token was issued after the user's
   `tokensValidAfter`, and returns a **hub token**.
3. The app sends the hub token to the hub: `Authorization: Bearer <hubToken>`.

Hub token = JWT, `ES256`, header `kid`. Claims:

| claim | value |
|---|---|
| `iss` | `sconce-relay` |
| `aud` | hub ID |
| `sub` | user ID (Firebase uid) |
| `role` | `owner` \| `admin` \| `viewer` |
| `sid` | app session ID (one per installed app; used to end that session's streams) |
| `iat`, `exp` | normal token: `exp = iat + 300`. Offline token: `exp = iat + 43200` |
| `off` | `true` for an offline token |

Offline tokens are issued only to owner and admin, only on request (`{"offline": true}`),
and only for use when the phone cannot reach the relay (home broadband down, phone on home
Wi-Fi). The app stores at most one per hub, in secure storage.

The hub must reject a token when any of these is true:
* signature does not verify against the relay keys it holds, `aud` ≠ its ID, or it has expired;
* `sub` is not in its member list (from `members.sync`);
* `iat` < that member's `tokensValidAfter` (from `members.sync` or `revoke`);
* `sid` appears in a `revoke` message newer than `iat`.

The role in the token is a hint; the hub uses the role from its member list when they differ.

**Sign out everywhere.** The relay sets `tokensValidAfter = now` for the user, revokes
their Firebase refresh tokens, and sends `revoke` to every hub they belong to. A connected
hub closes that user's WebSockets and live sessions at once (target: under 10 s; required:
under 60 s). A hub that is offline from the relay applies it on reconnect.

### 2.2 Roles

| action | viewer | admin | owner |
|---|:-:|:-:|:-:|
| see hub, cameras, events, clips, live view, snapshots | ✓ | ✓ | ✓ |
| download and share clips | ✓ | ✓ | ✓ |
| own notification settings, quiet hours, snooze | ✓ | ✓ | ✓ |
| change mode (Home/Away/Night) | | ✓ | ✓ |
| camera settings, alert settings, mode camera lists | | ✓ | ✓ |
| add or remove cameras, mark important, delete events | | ✓ | ✓ |
| invite or remove viewers and admins | | ✓ | ✓ |
| rename hub, read home Wi-Fi details for camera setup | | ✓ | ✓ |
| release (unclaim) hub, remove an admin's owner rights | | | ✓ |

A member may always remove themselves (leave). Nobody can remove the owner.

### 2.3 What the relay may and may not know

The relay stores: accounts' profile fields, hub IDs and names, membership and roles,
invites, phone push tokens, hub online/last-seen, ephemeral encrypted push blobs (24 h).
It must not receive: video, snapshots, clips, the arming mode, events in readable form,
camera names, or Wi-Fi passwords. Push contents are encrypted with the **home key**
(§7.3), which only member phones and the hub hold.

---

## 3. Local discovery

The hub advertises by mDNS/DNS-SD:

* service `_sconce._tcp`, port `443` (mock: configurable), instance name `Sconce hub <hubId>`
* TXT: `id=<hubId>`, `api=1`, `fp=<first 16 hex chars of the cert SHA-256>`, `claimed=0|1`

The app treats a hub as **local** when it finds a matching `id`, can connect, and the TLS
certificate's SHA-256 equals the pinned value. Otherwise it uses the relay. It re-checks
when the phone's network changes. The app may race both paths and keep the first that
succeeds, preferring local.

The hub's TLS certificate is self-signed (ECDSA P-256), created on first boot, valid for
years, kept across firmware updates, replaced only by a factory reset.

---

## 4. Pairing a hub

### 4.1 What the QR sticker carries

```
sconce://hub?v=1&id=HUB-7Q3K9X&c=K4M2Q7XWZP3TZB6NAR5VYC2HJA
```

* `id` – hub ID.
* `c` – claim code: 128 random bits, RFC 4648 base32, no padding (26 chars). Unique per hub,
  set at manufacture. The hub keeps it; the relay never needs it in advance.

The claim code works for one successful claim. After a claim the hub refuses setup and
claims until it is **released** by the owner (§5.4) or **factory reset** with its button.
The printed code works again after either. Holding the code is not enough to take a hub:
a claim also needs a `setupNonce`, which only the phone that ran setup next to the hub has.

Keys derived from the claim code (HKDF-SHA256, `ikm` = claim code as ASCII, `salt` = hub ID):

| name | `info` | length | use |
|---|---|---|---|
| `K_setup` | `sconce-setup-v1` | 32 | setup handshake proofs |
| `K_ap` | `sconce-softap-v1` | 10 | temporary Wi-Fi password = base32 of these 10 bytes (16 chars) |

### 4.2 Setup transports

Setup messages are the same JSON requests over either transport:

* **Bluetooth LE (preferred, if `ble` is available on the hub image).** GATT service
  `5c0e0001-6b1a-4c55-9a3d-1f0c5e7a0001`, one characteristic `…0002` (write + notify).
  Each request/response is a frame: 2-byte big-endian length + JSON
  `{"op":"hello","body":{…}}`. Responses `{"op":"hello","status":200,"body":{…}}`.
  After `auth` succeeds, the frame payload (the same JSON) is replaced by
  nonce(12) ‖ AES-256-GCM ciphertext ‖ tag(16) of it, using
  `K_session = HKDF(K_setup, salt = clientNonce ‖ hubNonce, info = "sconce-setup-session")`,
  AAD = `setupId`. A frame longer than one write (MTU − 3 bytes) is split across writes or
  notifications and reassembled by its length prefix; one request is in flight at a time.
  Test vector: `kSessionHex` in `contract/fixtures/crypto_cases.json`. *(BLE details are a draft pending confirmation that
  Bluetooth works on the final hub image.)*
* **Temporary Wi-Fi (fallback, always available).** The hub broadcasts SSID
  `Sconce-Setup-<last 4 of hub ID>`, WPA2 password from `K_ap`. The phone joins it and calls
  `https://192.168.4.1/setup/v1/…`. TLS protects the bodies; the hub's certificate is
  authenticated by the `hello` proof below.

The hub keeps the temporary network up until Wi-Fi setup succeeds, plus 2 minutes, and turns
it on again when it has no working Wi-Fi for 5 minutes and is unclaimed.

### 4.3 Setup endpoints (only while unclaimed; otherwise `404 SETUP_CLOSED`)

Rate limit: 10 `hello`/`auth` attempts per minute; after 20 failures in 10 minutes, the hub
refuses setup for 10 minutes.

**`POST /setup/v1/hello`**
```json
// request
{ "clientNonce": "<base64, 16 bytes>" }
// response 200
{ "setupId": "stp_…", "hubId": "HUB-7Q3K9X", "hubNonce": "<base64, 16 bytes>",
  "certSha256": "<hex, 64 chars>", "apiVersion": 1, "ble": true,
  "proof": "<base64 HMAC-SHA256(K_setup, 'hub' ‖ clientNonce ‖ hubNonce ‖ certSha256)>" }
```
The app recomputes `proof`. If it does not match, stop: this is not the hub on the sticker.
On the Wi-Fi path, the app must also check the TLS certificate it is talking to has
`certSha256`. From now on the app pins `certSha256`.

**`POST /setup/v1/auth`**
```json
{ "setupId": "stp_…", "proof": "<base64 HMAC-SHA256(K_setup, 'app' ‖ hubNonce ‖ clientNonce)>" }
// 204, or 401 SETUP_PROOF_INVALID
```

All further setup calls carry `setupId` (query or body) and fail with `401` before `auth`.

**`GET /setup/v1/networks?setupId=`** – Wi-Fi networks the hub can see, strongest first.
```json
{ "items": [ { "ssid": "Kumar Home", "rssi": -48, "secure": true, "band": "2.4GHz" } ] }
```
The Pi Zero 2 W has 2.4 GHz only; the app says so when the user's network is not listed.

**`POST /setup/v1/wifi`**
```json
{ "setupId": "stp_…", "ssid": "Kumar Home", "password": "…", "hidden": false }
// 202
```

**`GET /setup/v1/status?setupId=`** – poll every 1 s (on BLE: notifications).
```json
{ "state": "connecting_relay", "detail": null, "internetPath": "broadband", "setupNonce": null }
```
`state` values, in order: `idle`, `connecting_wifi`, `getting_address`, `checking_internet`,
`connecting_relay`, `ready`. Failure states (the app offers "try again" / "change network"):
`wrong_password`, `network_not_found`, `no_address`, `no_internet`, `relay_unreachable`.
When `state` is `ready`, `setupNonce` (base64, 16 bytes) is set. It is valid for 30 minutes
and only for the latest `setupId`. If broadband fails but the SIM works, the hub may reach
`ready` with `internetPath: "sim"`; the app tells the user.

### 4.4 Full sequence

1. App: user signed in, email verified. Ask camera permission; scan QR; parse `id`, `c`.
2. App: ask Bluetooth permission; look for the hub's BLE service with matching hub ID in the
   advertisement (local name `Sconce-<last 4>`). Not found in 15 s, or Bluetooth refused →
   offer the temporary Wi-Fi path (join `Sconce-Setup-XXXX` with `K_ap`).
3. `hello` → verify proof → `auth`.
4. `networks` → user picks network, types password → `wifi`.
5. Poll `status` until `ready` or a failure state. Show each step in plain words.
6. Phone leaves the temporary Wi-Fi (if used) and returns to normal internet.
7. Relay: `POST /v1/hubs/claim` with `hubId`, `claimCode`, `setupNonce`, `name`.
   Relay → hub `claim.verify` → hub checks code and nonce, sets owner → `claim.result`.
8. App stores hub ID and `certSha256`. Gets a hub token, calls `GET /api/v1/home-key`,
   connects the real-time channel. Hub is ready; next step is adding a camera.

Timeouts the app should use: BLE scan 15 s, each setup call 10 s, Wi-Fi join up to 60 s,
reaching `ready` up to 90 s, claim 20 s (retry claim on `HUB_OFFLINE` for up to 60 s,
because the hub may still be connecting to the relay).

---

## 5. Relay API (`https://relay.<domain>/v1`)

All calls: `Authorization: Bearer <Firebase ID token>`, except where noted.

### 5.1 Account

| method | path | body / result |
|---|---|---|
| GET | `/me` | `{uid, email, emailVerified, displayName, phone, photoUrl, emergencyContact: {name, phone} \| null, createdAt}` |
| PATCH | `/me` | any of `displayName`, `phone`, `emergencyContact` |
| PUT | `/me/photo` | `image/jpeg` body, ≤ 1 MB, stored resized to 512 px → `{photoUrl}` |
| DELETE | `/me/photo` | 204 |
| POST | `/me/devices` | `{deviceId, fcmToken, platform: "ios"\|"android", appVersion}` → 204. Re-send whenever the push token changes |
| DELETE | `/me/devices/{deviceId}` | 204 (on sign-out) |
| POST | `/me/sessions/revoke-all` | 204. See §2.1 |
| DELETE | `/me` | needs Firebase `auth_time` within 5 min, else `403 RECENT_LOGIN_REQUIRED`. Releases every hub the user owns (§5.4), removes their memberships, devices, profile and Firebase user. `202 {"completesBy": "…"}` (target: minutes; required: within 7 days) |

### 5.2 Hubs and tokens

| method | path | body / result |
|---|---|---|
| POST | `/hubs/claim` | `{hubId, claimCode, setupNonce, name}` → `201 {hubId, name, role: "owner"}`. Errors: `CLAIM_CODE_INVALID`, `HUB_ALREADY_OWNED`, `HUB_OFFLINE`, `EMAIL_NOT_VERIFIED`, `RATE_LIMITED` (5 per 10 min per account, 10 per hour per hub) |
| GET | `/me/hubs` | `{items: [{hubId, name, role, online, lastSeenAt, certSha256, notifyHubOffline}]}` |
| PATCH | `/hubs/{hubId}` | `{name}` (admin+). The app also sends `PATCH /api/v1/hub` |
| DELETE | `/hubs/{hubId}` | owner only: release (§5.4) → 202 |
| POST | `/hubs/{hubId}/token` | `{sid, offline?: bool}` → `{token, expiresAt}`. 60 per minute per account |
| GET | `/turn-credentials` | `{iceServers: [{urls: [...], username?, credential?}], ttlS}` |
| GET | `/hubs/{hubId}/tunnel` | WebSocket upgrade, see §5.5 |
| GET | `/blobs/{blobId}` | encrypted thumbnail bytes (`application/octet-stream`). Member of the blob's hub only |
| GET | `/.well-known/jwks.json` | no auth. Public keys for hub tokens |

`certSha256` in `/me/hubs` lets an invited member connect for the first time. It comes from
the hub's own `hello` to the relay, so it is only as trustworthy as the relay. When the
member opens an invite link that carries the fingerprint (§5.3), the app uses that instead.
*Open question: whether this trust-on-first-use is acceptable.*

TURN credentials use the coturn REST scheme: `username = "<unix expiry>:<uid>"`,
`credential = base64(HMAC-SHA1(sharedSecret, username))`, TTL 1 h.

### 5.3 Members and invites

| method | path | body / result |
|---|---|---|
| GET | `/hubs/{hubId}/members` | `{items: [{uid, displayName, email, photoUrl, role, joinedAt}]}` |
| PATCH | `/hubs/{hubId}/members/{uid}` | `{role: "admin"\|"viewer"}` |
| DELETE | `/hubs/{hubId}/members/{uid}` | remove (or leave, if `uid` is yours). Relay sends `revoke` + `members.sync` to the hub; the hub rotates the home key. Access ends at once |
| PATCH | `/hubs/{hubId}/members/me` | `{notifyHubOffline: bool}` (the one alert the relay itself sends) |
| POST | `/hubs/{hubId}/invites` | `{email, role}` → `201 {id, email, role, status: "pending", expiresAt, link}` (7 days) |
| GET | `/hubs/{hubId}/invites` | pending invites for this hub |
| DELETE | `/hubs/{hubId}/invites/{inviteId}` | cancel |
| GET | `/me/invites` | pending invites addressed to my **verified** email: `{items: [{id, hubId, hubName, role, invitedBy: {displayName}, expiresAt}]}` |
| POST | `/invites/{inviteId}/accept` | `{hubId, name, role}`; `403 EMAIL_NOT_VERIFIED` if the email is not verified |
| POST | `/invites/{inviteId}/decline` | 204 |

The relay does **not** send invite emails in v1 (that needs a paid or rate-limited email
service). The app shares `link` with the phone's share sheet (WhatsApp, SMS, email). The
inviting app adds the hub fingerprint as a URL fragment, which never reaches a server:
`https://<domain>/i/<inviteId>#fp=<certSha256>`. The invite only works for the invited email.

### 5.4 Releasing a hub

Owner calls `DELETE /hubs/{hubId}` (or deletes their account). The relay removes every member,
sends `revoke` for all of them, then `release` to the hub. The hub must delete all recordings,
events, snapshots, settings and members, forget its Wi-Fi only if `forgetWifi` is set, and
return to the unclaimed state, where setup and the printed claim code work again. If the hub
is offline, the relay keeps the release pending and sends it on reconnect; access is already
cut at the relay.

### 5.6 Clip backups (Phase 3)

Optional, off by default, per home (the owner turns it on, §7.13). Only clips marked important.
The hub seals each clip with the current home key (AES-256-GCM, nonce ‖ ciphertext+tag, AAD =
`hubId|eventId|clip`) before it leaves the house; the relay and the object store (Cloudflare R2)
only ever hold ciphertext. The relay keeps a list per hub and signs short-lived links:

* hub → relay `backup.put {id, eventId, keyId, sizeBytes, ts: startedAt}`; relay → hub
  `backup.url {id, eventId, url}` (signed PUT, 15 min) or `{…, error: "BACKUP_FULL"}` (1 GB per
  home). The hub uploads to `url`, then sends `backup.done {eventId}`.
* hub → relay `backup.delete {eventId}` (or no `eventId`: all of this hub's) when a clip is
  un-marked or deleted or backup is turned off. The relay deletes the objects.
* Releasing a hub (§5.4) or deleting the owner's account deletes all of its backups.

| method | path | role | notes |
|---|---|---|---|
| GET | `/hubs/{hubId}/backups` | member | `{items: [{id, eventId, keyId, sizeBytes, startedAt, createdAt}], usedBytes, limitBytes}` newest first |
| GET | `/hubs/{hubId}/backups/{id}/download` | member | `{url, keyId, eventId}`: a signed GET, 5 min. The app opens it with the home key `keyId` |

This is what keeps important clips when the hub is stolen or its card fails: any member's phone
can still list, download and open them.

### 5.5 Tunnel

`GET wss://relay/v1/hubs/{hubId}/tunnel` with the Firebase ID token header. The relay checks
membership, asks the hub to open a stream (§6), and joins the two. Binary WebSocket frames
carry raw bytes in both directions; text frames are not used. Closing either side closes
the other. The app runs TLS 1.3 to the hub inside it (SNI `<hubId>.sconce.local`), checks the
pinned certificate, and then speaks HTTP/1.1 (and WebSocket upgrades) exactly as on the LAN.

Limits: 6 open tunnels per account per hub; idle tunnels close after 5 min without bytes.

Implementation note (both ends): when a WebSocket stands in for a TCP socket under TLS and
HTTP, its read and write deadlines must behave like a socket's (time out and recover), not close
the WebSocket. HTTP stacks set short deadlines while upgrading a request to WebSocket. The mock
puts a pipe between the two (`mock_hub/internal/api/wsconn.go`).
`503 HUB_OFFLINE` if the hub is not connected.

---

## 6. Hub ↔ relay control link

The hub keeps one WebSocket open to `wss://relay/v1/hub/connect`. Indian mobile networks put
the SIM behind carrier NAT, so all connections start at the hub. Text frames, one JSON
message each: `{"type": "...", "id": "...", ...}`. `id` is set on requests that expect a reply.

**Hub authentication.** Each hub has an Ed25519 identity key made at manufacture; the public
key is registered with the relay at manufacture *(process to be decided)*. First message:

```json
{ "type": "hello", "hubId": "HUB-7Q3K9X", "publicKey": "<base64>", "ts": 1764430000,
  "sig": "<base64 Ed25519 over 'sconce-hub-hello|<hubId>|<ts>'>",
  "firmware": "0.1.0", "certSha256": "<hex>", "claimed": true }
```
Relay replies `welcome`: `{type, jwks, turn: {iceServers, ttlS}, members: [...] | null,
pendingRelease: bool}`. `ts` must be within 5 minutes of relay time.

**Keep-alive.** The relay sends WebSocket pings every 25 s (keeps carrier NAT open; about
3 MB/month on the SIM). The hub reconnects with backoff 1 s → 60 s when the link drops, and
moves the link to the SIM when broadband fails.

| direction | type | fields | notes |
|---|---|---|---|
| relay→hub | `claim.verify` | `id, uid, claimCode, setupNonce` | hub replies `claim.result {id, ok, error?}`. `error` is a code from §1.2 |
| relay→hub | `members.sync` | `members: [{uid, role, tokensValidAfter}]` | full list; replaces the hub's copy |
| relay→hub | `revoke` | `uid?, sid?, before` | end matching WebSockets and live sessions now; reject tokens with `iat < before` |
| relay→hub | `stream.open` | `streamId` | hub dials `wss://relay/v1/hub/stream/{streamId}` (same hello signature in a `X-Hub-Auth` header) and pipes binary frames into its local TLS listener |
| relay→hub | `release` | `forgetWifi` | §5.4. Hub replies `release.done {id}` when wiped |
| relay→hub | `turn` | `iceServers, ttlS` | refreshed before expiry |
| hub→relay | `notify` | `id, recipients: [uid], priority: "high"\|"normal", collapseKey, data, blob?` | §7.3. Relay replies `notify.result {id, sent, failed}` |
| hub→relay | `status` | `name?` | optional, hub name changes only |

The relay itself sends one alert: **hub offline**, to members with `notifyHubOffline`, when a
claimed hub's control link has been down for 3 minutes (and "back online" when it returns).

---

## 7. Hub API (`https://<hub>/api/v1`)

All calls need `Authorization: Bearer <hub token>` (§2.1). Roles per §2.2. IDs from the app
are never trusted: the hub checks every camera, event and session belongs to this hub and
is visible to this member.

### 7.1 Hub, home key, Wi-Fi

**`GET /hub`**
```json
{ "id": "HUB-7Q3K9X", "name": "Home", "apiVersion": 1, "firmware": "0.1.0",
  "timezone": "Asia/Kolkata",
  "features": { "person": false, "ble": true, "talk": false, "siren": false, "zones": false,
                "labels": [] },
  "limits": { "maxCameras": 3, "maxLiveSessions": 2 },
  "mode": "away",
  "internet": { "path": "broadband", "relayConnected": true,
                "sim": { "present": true, "signal": 3, "operator": "Jio", "dataUsedThisMonthBytes": 182000000 } },
  "power": { "source": "mains", "batteryPercent": 100, "minutesLeft": null },
  "storage": { "totalBytes": 125000000000, "usedBytes": 41000000000 },
  "cameraCount": 2 }
```
`internet.path`: `broadband` | `sim` | `none`. `sim.signal`: 0–4 or `null`.
`power.source`: `mains` | `battery`; `minutesLeft` only on battery.

**`PATCH /hub`** `{name}` (admin+).

**`GET /home-key`** → `{keyId, key: "<base64, 32 bytes>", previous: [{keyId, key}]}`. Any
member. `previous` keeps the last 2 keys so older notifications still open. The hub makes
a new key when a member is removed and sends `hub.updated` so apps refetch.

**`GET /setup/wifi`** (admin+) → `{ssid, password}`. Used only to set up a camera (§8). The
app must not store it.

### 7.2 Cameras

Camera object:
```json
{ "id": "CAM-4F2A1C", "name": "Front door", "place": "front_door", "placeLabel": null,
  "setupState": "online", "setupError": null,
  "online": true, "lastSeenAt": "2026-11-29T21:04:11+05:30",
  "armed": true, "nightVision": false, "privacy": false,
  "battery": { "onBattery": false, "percent": 96 },
  "wifi": { "rssi": -61, "quality": "good" },
  "firmware": "0.1.0", "lastSnapshotAt": "2026-11-29T21:04:00+05:30" }
```
`place`: `front_door` | `gate` | `garden` | `custom` (then `placeLabel` is the user's text).
`setupState`: `waiting_for_camera` | `connecting` | `online` | `failed`. `setupError` when
failed: `wrong_wifi_password`, `hub_not_found`, `adoption_key_mismatch`, `timeout`.
`armed`: computed by the hub for now (§9). `privacy: true` means the camera is turned off
from the app: the hub takes no video from it, so no live view, snapshots, recording, motion,
person or tamper events, and `armed` is false. Switching privacy on ends every live view of it at once
(`live.ended` reason `privacy`). Health events (`camera_offline`, `camera_battery_low`) still
come. The camera's status light should go dark too, so nobody in the house wonders. `wifi.quality`: `good` (≥ −65), `fair` (≥ −75), `poor`.

| method | path | role | notes |
|---|---|---|---|
| GET | `/cameras` | any | `{items: [camera]}` |
| GET | `/cameras/{id}` | any | |
| PATCH | `/cameras/{id}` | admin | `name`, `place`, `placeLabel`, `privacy` |
| DELETE | `/cameras/{id}` | admin | camera is told to forget the hub. Its events stay, marked `cameraRemoved` |
| POST | `/cameras/adopt` | admin | `{cameraId, adoptionKey, name, place, placeLabel?}` → `202 camera` (`setupState: waiting_for_camera`). `CAMERA_LIMIT`, `ADOPTION_KEY_INVALID`, `CONFLICT` if already adopted |
| GET | `/cameras/{id}/snapshot` | any | `image/jpeg`, `?maxWidth=` (default 640). Header `X-Captured-At`. `Cache-Control: no-store` |
| GET | `/cameras/{id}/alerts` | any | alert settings, below |
| PUT | `/cameras/{id}/alerts` | admin | whole object |
| POST | `/cameras/{id}/snooze` | any | `{minutes}` (1–1440, or 0 to cancel) → `{snoozedUntil}`. Per user |
| POST | `/cameras/{id}/record` | any | `{seconds}` (5–60) → `201 event` of type `manual`. Saves a clip on the hub |

Alert settings:
```json
{ "enabled": true, "sensitivity": "medium",
  "schedule": { "enabled": true,
                "windows": [ { "days": ["mon","tue","wed","thu","fri"], "start": "09:00", "end": "18:00" },
                             { "days": ["sat","sun"], "start": "22:00", "end": "06:00" } ] },
  "zones": [ { "id": "z1", "name": "Gate", "kind": "alert",
               "points": [[0.10,0.20],[0.55,0.20],[0.55,0.95],[0.10,0.95]] },
             { "id": "z2", "name": "Road", "kind": "ignore",
               "points": [[0.0,0.85],[1.0,0.85],[1.0,1.0],[0.0,1.0]] } ] }
```
`sensitivity`: `low` | `medium` | `high` (passed to the camera's motion detector).
A window whose `end` ≤ `start` runs past midnight and belongs to the day it starts.
`schedule.enabled: false` means always on. Max 14 windows.

**Activity zones** (`zones`, may be empty): areas drawn on the camera picture. `points` are
fractions of the picture's width and height (0–1, top-left is 0,0), 3 to 12 per zone, at most 4
zones, `name` at most 30 characters, `id` unique per camera (the app makes it). The hub takes the
centre of the moving area and:
* ignores it inside any `ignore` zone (a road, a tree that moves in the wind);
* when the camera has `alert` zones, counts it only inside one of them;
* otherwise counts it.

Movement that does not count makes **no event** (no clip either): zones are about what the
camera notices, not about who is told. Health events are not affected. Test vectors:
`contract/fixtures/zone_cases.json` (even-odd point-in-polygon).

### 7.3 Modes, notifications, snoozes

| method | path | role | notes |
|---|---|---|---|
| GET | `/mode` | any | `{mode, changedAt, changedBy: {uid, displayName} \| null}` |
| PUT | `/mode` | admin | `{mode: "home"\|"away"\|"night"}` |
| GET | `/modes` | any | `{home: {cameraIds: []}, away: {cameraIds: [...]}, night: {cameraIds: [...]}}` |
| PUT | `/modes/{mode}` | admin | `{cameraIds}` |
| GET | `/me/notifications` | any | per-user settings, below |
| PUT | `/me/notifications` | any | whole object |
| GET | `/me/snoozes` | any | `{items: [{cameraId, snoozedUntil}]}` |

Defaults: a newly claimed hub starts in `away`, so the first test event alerts; the app's
"camera ready" screen says so and offers Home. A new camera is added to `away` and `night`;
`home` alerts on nothing.

Per-user notification settings:
```json
{ "types": { "motion": true, "person": true, "tamper": true, "camera_offline": true,
             "camera_battery_low": true, "hub_on_battery": true, "hub_internet_lost": true,
             "storage_low": true, "sim_data_high": true, "everyone_left": true, "auto_mode": true },
  "quietHours": { "enabled": false, "start": "23:00", "end": "06:00" },
  "labels": { "person": true, "vehicle": true, "animal": false },
  "critical": false }
```

**Push payload.** For each alert the hub sends `notify` to the relay. `data` is the FCM data
message (all strings):

```json
{ "v": "1", "kind": "event", "hubId": "HUB-7Q3K9X", "eventId": "evt_…",
  "keyId": "k3", "enc": "<base64(nonce12 ‖ AES-256-GCM ciphertext+tag)>", "blobId": "blob_…" }
```
* `enc` decrypts (home key `keyId`, AAD = `hubId|eventId`) to
  `{"type":"motion","labels":["vehicle"],"cameraId":"CAM-…","cameraName":"Front door","startedAt":"…"}`
  (`labels` only when the hub recognised something).
* `blob` (in `notify`, base64) is the thumbnail: JPEG ≤ 40 KB, ≤ 480 px wide, encrypted the
  same way with AAD = `hubId|eventId|thumb`. The relay stores it for 24 h and puts `blobId` in `data`.
* The relay sends to every device of each recipient, high priority, with a visible fallback
  title and body that reveal nothing ("New activity at home"). iOS: `mutable-content: 1`; a
  notification service extension decrypts, writes the text in the phone's language, attaches
  the thumbnail. Android: data message, built by the app.
* Notification actions: **View live** (opens live view for `cameraId`) and **Snooze 30 min**
  (calls `POST /cameras/{id}/snooze {"minutes": 30}`). Tapping opens the event.
* Target: under 5 s from event start to the phone, on broadband.

### 7.4 Events

Event object:
```json
{ "id": "evt_01JDX…", "seq": 10234, "cameraId": "CAM-4F2A1C", "cameraRemoved": false,
  "type": "motion", "labels": [],
  "startedAt": "2026-11-29T21:04:11+05:30", "endedAt": "2026-11-29T21:04:25+05:30",
  "modeAtEvent": "away", "alerted": true, "important": false,
  "thumbnail": true,
  "clip": { "available": true, "durationS": 14, "sizeBytes": 2100000 } }
```
`type`:

| type | camera? | needs arming? | clip? | meaning |
|---|:-:|:-:|:-:|---|
| `motion` | ✓ | ✓ | ✓ | movement seen |
| `person` | ✓ | ✓ | ✓ | movement the hub judged to be a person (only if `features.person`) |
| `tamper` | ✓ | ✓ | maybe | camera moved, covered, or view changed sharply |
| `manual` | ✓ | – | ✓ | user pressed record; never notified |
| `camera_offline` | ✓ | – | – | camera lost for 2 min |
| `camera_battery_low` | ✓ | – | – | camera on its backup cell below 20 % |
| `hub_on_battery` | – | – | – | hub lost mains power |
| `hub_internet_lost` | – | – | – | broadband down (sent over the SIM if possible) |
| `storage_low` | – | – | – | §7.5 |
| `sim_data_high` | – | – | – | SIM data at the warning level or the limit (§7.9) |
| `everyone_left` | – | – | – | every taking-part phone left; asks to switch to Away (§7.12) |
| `auto_mode` | – | – | – | the hub changed the mode by location (§7.12) |

`labels` (Phase 3): what the hub recognised in the movement, from `features.labels` (any of
`person`, `vehicle`, `animal`; empty when it could not tell, or when the hub cannot classify at
all). Only `motion` events carry labels (`person` events keep `["person"]`). The app ignores
labels it does not know.
`alerted`: whether any notification was sent. `endedAt` is `null` while ongoing.

| method | path | role | notes |
|---|---|---|---|
| GET | `/events` | any | filters: `cameraId` (repeatable), `type` (comma list), `label` (comma list: events with any of them), `from`, `to`, `important=true`. Paged |
| GET | `/events/{id}` | any | |
| PATCH | `/events/{id}` | admin | `{important}`. `IMPORTANT_LIMIT` |
| DELETE | `/events/{id}` | admin | deletes the clip and thumbnail too |
| GET | `/events/{id}/thumb.jpg` | any | `image/jpeg` |
| GET | `/events/{id}/clip.mp4` | any | H.264 MP4, `moov` at the front, supports `Range`. `?download=1` adds `Content-Disposition` |

Clips are H.264 (the hub re-encodes the camera's MJPEG), so they play on any phone.

### 7.5 Storage

**`GET /storage`**
```json
{ "totalBytes": 125000000000, "usedBytes": 41000000000, "importantBytes": 900000000,
  "importantLimitBytes": 25000000000, "cardHealth": "good",
  "retention": { "estimatedDays": 23, "basis": "last_7_days", "oldestClipAt": "2026-11-06T08:12:00+05:30" },
  "policy": { "cleanupAtPercent": 90, "cleanupToPercent": 85 } }
```
Rules the app explains to the user:
* When the card reaches `cleanupAtPercent`, the hub deletes the oldest clips that are not
  marked important until it is back at `cleanupToPercent`.
* Important clips are never deleted automatically. They may use up to 20 % of the card.
* `estimatedDays` = free and reclaimable space ÷ average daily recording over `basis`.
  `null` until the hub has a day of data.
* `storage_low` is raised when the hub can no longer free space (too many important clips)
  or `cardHealth` is `failing`.

### 7.6 Live view

| method | path | notes |
|---|---|---|
| POST | `/cameras/{id}/live` | start a session, below |
| POST | `/live/{sessionId}/heartbeat` | every `heartbeatIntervalS`. → 204 |
| PATCH | `/live/{sessionId}` | `{quality}` |
| DELETE | `/live/{sessionId}` | stop |
| GET | `/live/{sessionId}/stream.mjpeg` | MJPEG transport only |

Request:
```json
{ "transport": "webrtc", "quality": "low", "sdpOffer": "v=0…", "audio": false }
```
Response `201`:
```json
{ "sessionId": "live_…", "cameraId": "CAM-4F2A1C", "transport": "webrtc", "quality": "low",
  "estKbps": 300, "heartbeatIntervalS": 5, "idleTimeoutS": 15,
  "sdpAnswer": "v=0…", "mjpegUrl": null, "nightVision": false }
```

* `transport`: `webrtc` or `mjpeg`. `mjpeg` is allowed only on a direct LAN connection; through
  the relay → `400 TRANSPORT_NOT_ALLOWED`. The app uses `mjpeg` locally (lowest delay) and
  `webrtc` remotely.
* WebRTC in v1 is non-trickle: the app gathers ICE candidates (with servers from
  `/turn-credentials`) before sending the offer; the hub answers with its candidates
  included, within 3 s. Video is H.264 Constrained Baseline. The offer may include an audio
  m-line; the hub ignores it until `features.talk`. Signalling travels inside the pinned TLS,
  so the DTLS fingerprints cannot be swapped by the relay.
* `quality` targets. `estKbps` is what the app shows as data use (MB/min = kbps × 60 / 8000):

  | quality | resolution | fps | WebRTC kbps | ≈ MB/min |
  |---|---|---|---|---|
  | `low` | 640×360 | 8 | 300 | 2.3 |
  | `medium` | 960×540 | 12 | 600 | 4.5 |
  | `high` | 1280×720 | 15 | 1200 | 9 |

  MJPEG on the LAN uses far more (3–8 Mbps), which does not matter on home Wi-Fi.
  Real frame rates will vary between 5 and 20; the app must cope with stalls.
* The hub ends a session when no heartbeat arrives for `idleTimeoutS`, the camera goes offline,
  the token is revoked, or the WebRTC connection fails, and sends `live.ended`.
* At most `limits.maxLiveSessions` sessions across the hub → `503 STREAM_BUSY`. Two viewers of
  the same camera at the same quality may share one encode and count once.
* Snapshot and record in live view: the app may grab a frame locally; "record" uses
  `POST /cameras/{id}/record`.

### 7.6a Sound: talk, siren, messages

**Two-way audio** rides on a WebRTC live session started with `"audio": true`: the offer adds
an audio m-line (`sendrecv`, Opus 48 kHz). The hub sends the camera's microphone all the time
and plays the phone's audio on the camera speaker **only while that session holds the talk
turn**. MJPEG has no sound, so on the home network the app switches to WebRTC (host
candidates are enough) when the person wants sound.

| method | path | role | notes |
|---|---|---|---|
| POST | `/live/{sessionId}/talk` | any | `{"on": true}` takes the turn, `{"on": false}` gives it back → 204. `409 TALK_BUSY` while someone else talks to this camera. Ending the session gives the turn back |
| POST | `/cameras/{id}/sound` | any | `{"sound": "siren", "seconds": 30}` (5–120, default 30) or `{"sound": "message", "messageId": "msg_…"}` → `202 {playing: sound}`. Replaces what is playing. `CAMERA_OFFLINE`, `CAMERA_PRIVATE` |
| DELETE | `/cameras/{id}/sound` | any | stop → 204 |
| GET | `/messages` | any | `{items: [message]}` |
| POST | `/messages?name=…&durationS=…` | admin | body: the recording, `Content-Type: audio/mp4` (AAC), ≤ 15 s, ≤ 400 KB → `201 message`. At most 6: `409 MESSAGE_LIMIT` |
| GET | `/messages/{id}/audio` | any | `audio/mp4` |
| DELETE | `/messages/{id}` | admin | → 204 |

Camera object additions: `"sound": null | {"sound": "siren"|"message", "messageId": …, "until":
"…", "startedBy": "<uid>"}` and `"talking": true|false`, so every phone shows that the speaker
is in use. Message: `{"id", "name", "durationS", "sizeBytes", "createdAt"}`; changes arrive as
`messages.updated {items}`. Sounds and talking make no event; the activity log records them.

### 7.8 Activity log

The hub keeps what happened in the home, for the owner and admins: who watched live, who changed
settings, sounds played, members joining and leaving, and **sign-ins from new phones** (the first
request from a session ID the hub has not seen for that member). Entries name the member by
`uid` only; the app shows names from the relay's member list. Kept 90 days, at most 2000 entries.

**`GET /activity?before=<id>&limit=50`** (admin; `limit` ≤ 200) → newest first:
```json
{ "items": [ { "id": "act_…", "at": "2026-12-01T21:04:11+05:30", "kind": "live_viewed",
               "uid": "u_123", "cameraId": "CAM-4F2A1C", "detail": { "remote": "true" } } ],
  "nextBefore": "act_…" }
```
`nextBefore` is null on the last page.

| kind | cameraId | detail |
|---|---|---|
| `live_viewed` | yes | `remote`: `"true"` through the relay |
| `talked`, `siren` | yes | |
| `message_played` | yes | `name` |
| `privacy_on`, `privacy_off` | yes | |
| `camera_renamed` | yes | `name` |
| `alerts_changed`, `zones_changed` | yes | |
| `mode_changed`, `modes_changed` | | `mode`; `auto: "true"` and empty `uid` when the hub did it (§7.12) |
| `hub_renamed` | | `name` |
| `message_added`, `message_removed` | | `name` |
| `member_joined`, `member_role` | | `role` |
| `member_left` | | |
| `new_phone` | | |
| `sim_settings_changed`, `update_started`, `sms_changed`, `sms_test`, `auto_arm_changed` | | |
| `backup_changed` | | `enabled` |

The app treats unknown kinds as "Something changed" so the hub can add kinds later.

### 7.9 SIM data meter

SIM data costs the household money, so the hub counts what it sends and receives over the SIM
(not broadband), by day and by use, and warns before the plan runs out.

**`GET /sim/usage`** (any member):
```json
{ "periodStart": "2026-12-01", "periodEnd": "2026-12-31", "usedBytes": 812000000,
  "limitBytes": 2000000000, "warnPercent": 80, "resetDay": 1,
  "daily": [ { "date": "2026-12-01", "bytes": 41000000 } ],
  "byUse": { "live": 446600000, "alerts": 203000000, "control": 121800000, "other": 40600000 } }
```
`byUse`: `live` (live view and clips over the SIM), `alerts` (pushes and thumbnails), `control`
(the relay link), `other`. `daily` covers the period so far and adds up to `usedBytes`.

**`PUT /sim/usage-settings`** (admin) `{"limitBytes": 2000000000 | null, "warnPercent": 80,
"resetDay": 1}` → usage. `limitBytes` ≥ 100 MB or null (no limit, no warnings); `warnPercent`
50–95; `resetDay` 1–28 (the day the plan renews; the period runs from that day).

When the month's use crosses `warnPercent` of the limit, and again when it reaches the limit,
the hub raises a `sim_data_high` event (no camera, no clip). Like `storage_low`, quiet hours
mute it.

### 7.10 Firmware updates

The hub fetches signed images for itself and its cameras (it must check the signature before
installing; a failed install keeps the old image). Updates run only when someone starts them,
one device at a time: cameras first (over the home Wi-Fi), then the hub, which restarts last.

**`GET /updates`** (any member):
```json
{ "state": "downloading", "current": "CAM-4F2A1C", "percent": 50, "queue": ["CAM-4F2A1C","hub"],
  "done": 0, "error": null,
  "targets": [ { "target": "hub", "current": "0.1.0", "available": { "version": "0.2.0",
                 "notes": "Faster live view.", "sizeBytes": 18000000 } },
               { "target": "CAM-4F2A1C", "name": "Front door", "current": "0.1.0", "available": null } ] }
```
`state`: `idle`, `downloading` (`percent`), `installing`, `restarting`, `done`, `failed` (`error`).
`done` counts finished targets.

**`POST /updates/install`** (admin) `{"targets": ["hub", "CAM-…"]}` (empty or absent: everything
with an update) → `202` updates. `409 UPDATE_RUNNING` while one runs; `503 CAMERA_OFFLINE` if
a chosen camera is offline. Progress arrives as `update.progress {updates}`. While the hub
restarts the app loses it for a minute; it reconnects on its own and reads `GET /updates`.
The app tells people not to unplug anything until it says done.

### 7.11 SMS fallback

When an alert cannot go out as a push (no internet, relay unreachable) but the hub's SIM has
signal, the hub texts the numbers the owner chose, from its own SIM. Texts cost money on the
hub's SIM plan, so they are capped: **at most 10 a day per hub, and one per event type per
hour**. An SMS is not encrypted, so it says only the home's name, what, which camera and when
(`Sconce Home: movement at Front door, 9:04 PM. Open the app when you can.`), never a link.
Only alerts that some member would have received (§9) are texted.

| method | path | role | notes |
|---|---|---|---|
| GET | `/sms` | admin | `{"enabled": true, "numbers": [{"name": "Priya", "phone": "+919876543210"}], "dailyCap": 10, "sentToday": 2}` |
| PUT | `/sms` | owner | `{enabled, numbers}`; at most 3 numbers, E.164 |
| POST | `/sms/test` | owner | texts every number now (counts toward the cap) → `202 {"sent": 2, "sms": {…}}`. `503 NO_SIM_SIGNAL`, `429 SMS_LIMIT` |

The app offers the owner's phone and emergency contact from their profile (§5.1) as numbers.

### 7.12 Arming by location

Each person may let their phone tell the home when they leave and arrive. The phone keeps the
home's location to itself and watches a circle around it (about 150 m) with the operating
system's geofencing. On leaving or arriving it sends only the state, through the relay (the
phone may be far from home):

**`PUT /v1/hubs/{hubId}/presence`** (relay, any member) `{"deviceId": "<install ID>", "state":
"home"|"away"|"off"}` → 204, passed to the hub as control message `presence {uid, deviceId,
state, ts}`. `off` means this phone stopped taking part. The relay stores nothing.
`503 HUB_OFFLINE` if the hub is not connected (the phone retries on the next change).

The hub (**`GET /auto-arm`** any member, **`PUT /auto-arm`** admin `{enabled, disarmOnArrival}`):
```json
{ "enabled": true, "disarmOnArrival": false, "confirmationsLeft": 2, "phones": 3 }
```
* When **every** taking-part phone of every member is `away` and the mode is not `away`: while
  `confirmationsLeft` > 0 the hub raises `everyone_left` (the app offers "Switch to Away"); a
  member switching to Away within 15 minutes counts as a yes (`confirmationsLeft` − 1). With no
  questions left the hub switches to Away itself (`mode.changed` with `changedBy.uid` empty) and
  raises `auto_mode`. Turning the feature on again starts again at 3.
* `disarmOnArrival` (off by default): when someone arrives and the current Away was set by this
  feature, the hub switches to Home and raises `auto_mode`. A mode someone chose by hand is never
  undone automatically.
* Phones that do not take part are ignored; with none taking part nothing happens.

### 7.13 Cloud backup (Phase 3)

**`GET /backup`** (any member) `{"enabled": false, "full": false, "clips": 0, "usedBytes": 0,
"limitBytes": 1073741824}`; **`PUT /backup`** (owner) `{"enabled": true}`. Turning it on backs up
every clip already marked important; turning it off deletes every copy. Events carry
`"backedUp": true` once their copy is uploaded (`event.updated`). Flow and keys: §5.6.

### 7.7 Real-time channel

`GET /api/v1/ws` (WebSocket upgrade, hub token in the header). One per app.

Client → hub:
* `{"type":"subscribe","since":<last seq or 0>}` – first message. `0` means "nothing to
  replay". On first connect the app subscribes with `0`, then fetches current state; it keeps
  the highest `seq` it has seen and sends that when it reconnects.
* `{"type":"auth","token":"<new hub token>"}` – before the old one expires, to keep the socket.
* `{"type":"ping"}` → `{"type":"pong"}`.

Hub → client: first `{"type":"subscribed","data":{"seq":<current>}}`, then
`{"type": "...", "seq": 10235, "at": "…", "data": {…}}`. `seq` increases by one per message
for this hub. After `subscribe`, the hub replays messages after `since` that it
still has (at least the last 500 or 24 h); if it cannot, it sends `{"type":"resync"}` and the
app refetches everything.

| type | data |
|---|---|
| `event.created` / `event.updated` | `{event}` |
| `event.deleted` | `{id}` |
| `camera.updated` | `{camera}` (any change, including online, setup progress, night vision, armed) |
| `camera.removed` | `{id}` |
| `hub.updated` | `{hub}` |
| `mode.changed` | `{mode, changedBy}` |
| `modes.updated` | `{modes}` |
| `messages.updated` | `{items}` (recorded messages, §7.6a) |
| `update.progress` | `{updates}` (§7.10) |
| `alerts.updated` | `{cameraId, alerts}` |
| `storage.updated` | `{storage}` |
| `live.ended` | `{sessionId, reason: "idle"\|"camera_offline"\|"revoked"\|"failed"\|"busy"\|"privacy"}` |

Close codes: `4001` unauthenticated or revoked (do not reconnect until a new token is
obtained), `4008` token expired (get a token, reconnect).

---

## 8. Adding a camera

QR on the camera:
```
sconce://cam?v=1&id=CAM-4F2A1C&k=Q2W7ERT5YUBIO3PA6SDXFGZHJK
```
`k` is the camera's adoption key (128 bits, base32), set at manufacture.

1. App (admin): scan QR → `POST /cameras/adopt {cameraId, adoptionKey, name, place}`.
   The hub now expects this camera and will accept it only if it proves `k`.
2. App: `GET /setup/wifi` → home Wi-Fi details (held in memory only).
3. App → camera over Bluetooth, using ESP-IDF Wi-Fi provisioning, security 2 (SRP6a),
   username `sconce`, password = adoption key. Sends Wi-Fi details and a custom
   `sconce-hub` message: `{hubId, hubHost: "<hubId>.local", hubCertSha256}`.
   *(Needs firmware agreement. Phone-to-camera is proposed because the phone is beside the
   camera while it is being mounted; the hub may be out of Bluetooth range.)*
4. Camera joins Wi-Fi, finds the hub, proves its key. The hub sends `camera.updated` with
   `setupState` moving `waiting_for_camera` → `connecting` → `online`, or `failed` with
   `setupError`. The app shows each step and opens a live preview so the user can aim it.
5. Timeout: the hub sets `failed/timeout` after 3 minutes without the camera.

---

## 9. Arming and notification rules

The hub decides; the app uses the same rules to show what will happen (for example in the
schedule editor). Test vectors: `contract/fixtures/rules_cases.json`.

**Armed** (security alerts can fire for camera *C* at time *t*):
```
armed(C, t) = NOT C.privacy
              AND C.alerts.enabled
              AND C.id ∈ modes[currentMode].cameraIds
              AND (NOT C.alerts.schedule.enabled OR some window contains t)
```

**Notify member *U* about event *E*** at time *t*:
```
type is "manual"                                      → no
U.types[E.type] is false                              → no
E.labels not empty AND no label L in E.labels with
  U.labels[L] true or missing                         → no
E.type ∈ {motion, person, tamper} AND NOT armed(cam)  → no
E.cameraId snoozed by U until after t                 → no
U quiet hours contain t AND E.type ∈ {motion, person, storage_low, camera_battery_low,
                                        sim_data_high}
                                                      → no
otherwise                                             → yes
```
* `critical` (Phase 3, iPhone): this member's security alerts (motion, person, tamper) while the
  home is in Away or Night are sent marked critical: the hub sends them as a separate `notify`
  with `data.critical = "1"`, and the relay adds `interruption-level: critical` and a critical
  sound to the APNs payload. Needs Apple's critical-alerts entitlement in the app; phones without
  it treat them as normal alerts. Quiet hours still apply.
* Quiet hours mute routine alerts but never tamper, camera offline, hub on battery or hub
  lost internet, because those may mean a break-in.
* Snooze silences every alert type for that camera for that member, not hub alerts.
* A window contains `t` when `t`'s weekday (hub time zone) is in `days` and
  `start ≤ time < end`; or, when it crosses midnight, the start day from `start` to 24:00
  and the next day from 00:00 to `end`. Quiet hours use the same rule on every day.
* Events are always recorded, armed or not. Arming controls alerts, not recording.
* `person` events exist only when `features.person` is true; otherwise movement is `motion`.
* Labels (Phase 3) narrow motion alerts only when the hub recognised something: movement it
  could not name still alerts as `motion`. Animals are off by default (pets).

---

## 10. Limits and budgets the hub should meet

| item | target |
|---|---|
| first video frame, local (MJPEG) | ≤ 2 s after tap |
| first video frame, remote (WebRTC) | ≤ 3 s on Wi-Fi, ≤ 5 s on 4G |
| event → push on phone | ≤ 5 s on broadband |
| revoke → access ends | ≤ 10 s target, 60 s required |
| idle SIM data (control link) | ≤ 5 MB / month |
| live sessions | 2 at once (Pi Zero 2 W) |

---

## 11. Open items

1. Factory provisioning: who creates and records hub identity keys, claim codes and camera
   adoption keys, and how the relay learns hub public keys.
2. Bluetooth availability on the final hub image (temporary Wi-Fi stays as fallback).
3. Camera Wi-Fi provisioning by phone over Bluetooth (§8) needs firmware agreement.
4. Real camera frame rate and delay through the hub; whether clip re-encoding to H.264
   competes with live transcoding on the Pi Zero 2 W.
5. Whether the hub can tell people from other movement (`features.person`).
6. Trust-on-first-use of the hub fingerprint for invited members (§5.2).
7. Relay and TURN hosting choice and cost.

## Changelog

* v1 draft 1 – first proposal.
* v1 draft 6 (Phase 3) – labels: `features.labels`, event `labels`, `label` filter, member
  `labels` choices and the rule in §9. Member `critical` (§9). Cloud backup of important clips (§5.6, §7.13), event
  `backedUp`.
* v1 draft 5 (Phase 2) – privacy mode: camera `privacy`, `CAMERA_PRIVATE`, `live.ended`
  reason `privacy`. Activity zones in the alert settings (`zones`). Sound (§7.6a): live
  `audio`, talk turn, siren, recorded messages, camera `sound` and `talking`. Activity log
  (§7.8). SIM data meter (§7.9) and the `sim_data_high` event and notification type.
  Firmware updates (§7.10). SMS fallback (§7.11). Arming by location (§7.12), relay
  `PUT /hubs/{hubId}/presence`, events `everyone_left` and `auto_mode`.
* v1 draft 4 – `notifyHubOffline` in `/me/hubs`, so each member sees their own choice.
* v1 draft 3 – Bluetooth frame format after `auth` and its key test vector.
* v1 draft 2 – `subscribed` message and `since: 0` meaning; default mode after claim; tunnel
  implementation note. Found while building the mock.
