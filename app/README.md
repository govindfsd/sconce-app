# Sconce app (Flutter)

iOS 15+ and Android 8+ (API 26) from one codebase. Talks to the hub through one interface,
whether that is the mock, a hub on the home network, or a hub through the relay.

## Run it against the mock hub

**In VS Code:** open the repository folder (not `app/`), pick **Sconce (emulator + mock)** or
**Sconce (phone + mock)** in Run and Debug, and press F5. It starts the mock hub first.

**From a terminal:**

1. Start the mock (see `../mock_hub/README.md`):

   ```bash
   cd ../mock_hub && go run .
   ```

2. Run the app. On the **Android emulator**, the computer is `10.0.2.2` and these are the defaults:

   ```bash
   flutter run
   ```

   On a **real phone** on the same Wi-Fi, use the computer's LAN address (the mock prints it):

   ```bash
   flutter run --dart-define=RELAY_URL=http://192.168.1.20:8080 --dart-define=LOCAL_HUBS=HUB-DEV001=192.168.1.20:8443 --dart-define=SETUP_URL=https://192.168.1.20:8443
   ```

   Leave out `LOCAL_HUBS` to let the app find the hub by mDNS, or set it to nothing to force the relay path.

3. Create any account (dev sign-in: no Firebase needed). An email containing `unverified`
   stays unverified, to try the "check your email" screen.

| `--dart-define` | default | meaning |
|---|---|---|
| `RELAY_URL` | `http://10.0.2.2:8080` | relay base URL |
| `LOCAL_HUBS` | `HUB-DEV001=10.0.2.2:8443` | where to find hubs without mDNS (emulators can't see it) |
| `AUTH` | `dev` | `dev` = dev sign-in against the mock relay. Firebase is not wired in yet |
| `SETUP_URL` | `https://10.0.2.2:8443` | the hub during setup; a real hub on its temporary Wi-Fi is `https://192.168.4.1` |
| `SETUP_BLUETOOTH` | `true` | try Bluetooth before the hub's temporary Wi-Fi |
| `CAMERA_PROVISIONING` | `dev` | `dev`: the mock brings the camera online. Real cameras need firmware agreement first |

Onboarding against the mock: tap **Add hub**, then **Type the code instead** and copy the hub ID and
code from the mock's debug page (or scan its QR from a real phone). Wi-Fi password `wrongpass`
shows the wrong-password path. Then add a camera the same way.

## Tests

```bash
flutter test
```

* `test/data/rules_crypto_test.dart`: arming and notification rules and the setup/push crypto,
  checked against `../contract/fixtures/` (the same vectors the Go mock passes).
* `test/data/hub_data_layer_test.dart`: builds and starts the Go mock and runs the real data
  layer against it: setup handshake, claim, local and relay paths with certificate pinning,
  real-time channel, camera adoption, push decryption, live sessions, sign out everywhere.
  Skipped when Go is not installed.
* `test/data/onboarding_mock_test.dart`: the real hub and camera onboarding controllers against the
  mock: temporary Wi-Fi, wrong then right password, claim, naming, camera adoption, MJPEG frames
  for aiming, notification permission and push registration.
* `test/data/mjpeg_ble_test.dart`: MJPEG parsing and the Bluetooth setup frame format.
* `test/data/live_mock_test.dart`: live view against the mock: first picture in under 3 s at home,
  quality and data meter, snapshot and clip saved, pause, stream stopped on leaving, Low on mobile
  data, WebRTC failure falling back to pictures, two-views limit, camera going offline.
* `test/data/events_mock_test.dart`: events against the mock: paging, every filter, new events
  arriving live, important, delete, clip playback through the gateway with seeking, storage.
* `test/data/alerts_mock_test.dart`: every alert setting changed through the app's controllers
  changes which pushes the mock sends (types, quiet hours, camera off, schedule, snooze, modes).
* `test/data/sharing_mock_test.dart`: two real accounts against the mock: invite by link, accept
  (pinning the hub from the link), someone else cannot use the invite, viewer limits, make admin,
  removal ending the person's live connection within seconds, leaving, cancelling an invite.
* `test/data/settings_mock_test.dart`: profile and photo, hub name in both places, removing a
  camera, and deleting the account (which releases and wipes the hub) against the mock.
* `test/data/app_lock_test.dart`: PIN stored only as a salted hash; 5 wrong tries wait 30 s,
  10 sign out.
* `test/data/alert_status_test.dart`: the "alerts right now?" reason and schedule presets.
* `test/features/`: widget tests for sign-in, home, hub and camera onboarding, live view, events
  (timeline, filters, event screen for owner and viewer, storage), and alert settings
  (notifications, quiet hours, camera alerts, schedule editor, modes, viewer, sign out), and
  sharing (people, invite and share link, make admin, remove, viewer leaving, joining from home),
  app lock (set up after the first sign-in, locked next start, wrong and right PIN, fingerprint,
  relock after 2 minutes away, Not now, forgot PIN), and settings (profile, security, camera and
  hub settings, hub status, privacy, deleting the account).
* `test/data/push_decode_test.dart`: decrypting alerts with the home key, fetching a new key once
  after rotation, refusing tampered or unknown messages.

### End-to-end test

The Phase 1 journey through the real screens: sign up, add the hub (sticker, temporary Wi-Fi, home
Wi-Fi, claim, name), add a camera (scan, name, aim with live video, allow alerts), receive an
encrypted alert with its picture, open the event and its clip, then live view. The journey is
`test/e2e/e2e_flow.dart`; two runners use it.

```bash
flutter test test/e2e/e2e_mock_test.dart   # here: starts the Go mock, uses the real network
```

```bash
tool/e2e_device.sh                          # Android emulator (reaches this computer as 10.0.2.2)
```

```bash
tool/e2e_device.sh 192.168.1.20             # a real phone on the same Wi-Fi as this computer
```

The device script starts a fresh mock and runs `integration_test/e2e_test.dart` on the device
(`DEVICE=<id>` picks one). Camera scans and permission answers are supplied by the test, so it
checks the app rather than the phone's own dialogs.

## Layout

```
lib/
  app/        providers (config, sign-in, relay, hub clients), router, app shell
  core/       theme (placeholder colours), shared loading/empty/error views, error messages
  data/
    models/   wire types from the contract (freezed + json_serializable)
    rules/    arming and notification rules, hub time zone
    crypto/   setup handshake, AES-GCM for pushes, base32
    auth/     AuthService; DevAuthService for the mock (Firebase next)
    relay/    relay API
    hub/      HubConnector (local vs relay, pinning, tunnel bridge), HubClient, real-time, mDNS
    setup/    hub setup session over HTTPS (temporary Wi-Fi); Bluetooth transport next
    storage/  secure storage (Keychain / Keystore)
  features/   account, home (+ onboarding, live, events, alerts, sharing, settings to come)
  l10n/       app_en.arb; Tamil and Hindi are added as new .arb files
```

Generated code: after changing models run `dart run build_runner build`.

## How the hub connection works

`HubConnector` tries the hub on the home network first (mDNS or `LOCAL_HUBS`, 1.5 s), and
uses the relay otherwise. For the relay it opens a loopback port; each connection to it
becomes one relay tunnel, and the app's own TLS runs through it to the hub. Both paths use
an `HttpClient` that trusts only the hub's pinned certificate, so the relay sees only
encrypted bytes. Screens never see any of this.

## How live view works

At home the app plays the hub's MJPEG stream directly. Through the relay it uses WebRTC (the hub
turns the camera's MJPEG into H.264); if WebRTC does not connect within 10 s it falls back to a new
picture every 2 s and says so. The stream stops when the screen closes or the app goes to the
background, and the hub also stops it after 15 s without a heartbeat, so SIM data is never wasted.
On mobile data it starts at Low and shows MB a minute and MB used. A stalled stream keeps the last
picture with "Reconnecting…" and reconnects by itself. "Record 15 s" asks the hub to record a clip,
then downloads it and saves it to the phone with the snapshot button's photos.

## How clips play

The phone's video player fetches a URL itself, so it cannot pin the hub's certificate or send the
hub token. While an event is open the app runs a small server on `127.0.0.1` (`ClipGateway`) with a
random secret in the path; it forwards each request, including Range for seeking, through the
pinned hub connection. Download and Share fetch the clip the same way into a temporary file.

## Invite links

An invite is shared through the phone's share sheet as `https://<relay>/i/<inviteId>#fp=<hub fingerprint>`.
The part after `#` never reaches a server, so an invited phone that opens the link pins the hub
certificate it got from the inviting phone. Opening the link straight into the app needs a domain
with App Links / Universal Links set up (not done: it needs the domain and the app identifiers).
Until then the invited person signs in with the invited email, the invite shows on their home
screen, and the app trusts the relay's copy of the fingerprint on first use (contract open item 6).

## App lock

On by default after the first sign-in on a phone (the person can choose "Not now"). Fingerprint or
face first, a 4-digit PIN as fallback; the PIN is stored only as a salted PBKDF2 hash in the
Keychain / Keystore. The lock covers the app on every cold start and after 2 minutes in the
background; it sits above the router, so a notification's destination is still there afterwards.
5 wrong PINs: wait 30 s. 10 wrong PINs or "Forgot PIN": sign in again.

## Not tried on real hardware yet

* **WebRTC live view** (`features/live/webrtc_source.dart`): the hub side is tested in Go with a real
  WebRTC client; the phone side needs a device build.
* **Bluetooth hub setup** (`data/setup/ble_setup_transport.dart`): the frame format and encryption
  are tested; the Bluetooth link itself needs a hub image with Bluetooth.
* **Joining the hub's temporary Wi-Fi** (`PlatformTempWifi`): needs a phone, and on iOS the Hotspot
  Configuration capability enabled in Xcode.
* **Giving a camera its Wi-Fi** needs the camera firmware's Bluetooth provisioning agreed (contract
  section 8). Until then `CAMERA_PROVISIONING=dev` is the only working mode.

## Alerts

The relay sends only an encrypted payload; the phone decrypts it with the home key and writes
the text itself (contract section 7.3).

* **Development (`AUTH=dev`):** alerts come over the mock relay's push stream and show as a banner
  at the top of the app while it is open.
* **Firebase (`AUTH=firebase`):** Firebase Cloud Messaging. App open: the same banner. App in the
  background or closed (Android): `fcmBackgroundMessage` decrypts with the home key saved on the
  phone and shows a system notification with the picture, **View live** and **Snooze 30 min**.
  Tapping opens the event (under the app lock, if it is locked). A push the phone cannot read
  says only "New activity at home". iPhone: the system shows that plain text for now; decrypting
  there needs a notification service extension, built in Xcode on a Mac.

## Firebase

Firebase gives real sign-in (email and Google) and real push notifications. The free Spark plan
covers both. Phone-number sign-in stays off: SMS needs the paid plan. No Analytics or Crashlytics:
the manifest also switches off anything that would collect them.

**1. Create the project** (once), at https://console.firebase.google.com:

1. **Add project**, name it, and switch **Google Analytics off**.
2. **Build → Authentication → Get started → Sign-in method:** turn on **Email/Password** and **Google**.
3. **Project settings → General → Add app → Android**, package name `dev.sconce.sconce`, and the
   SHA-1 of your debug key (Google sign-in needs it). On Windows:

   ```bash
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android
   ```

4. Download **google-services.json**. Keep it out of the repository (it is in `.gitignore`).

**2. Give the app its settings** (from the `app` folder):

```bash
dart run tool/firebase_config.dart C:\path\to\google-services.json
```

This writes `app/firebase.json` (ignored by git). For a real phone, add the relay address as a
second argument, for example `http://192.168.1.20:8080`. `firebase.example.json` shows the fields.

**3. Let the mock relay check sign-ins and send pushes:** **Project settings → Service accounts →
Generate new private key**, and save the file as `mock_hub/service-account.json` (ignored by git;
it is a secret: never share or commit it).

**4. Run:** in VS Code, **Sconce (emulator + Firebase)**. It starts the mock with
`-firebase-project <your project ID> -fcm-credentials service-account.json` (it asks for the ID)
and the app with `--dart-define-from-file=firebase.json`. From a terminal:

```bash
cd ../mock_hub; go run . -data ./data-firebase -firebase-project YOUR_PROJECT_ID -fcm-credentials service-account.json
```

```bash
flutter run --dart-define-from-file=firebase.json
```

New accounts get a verification email; the app waits for it before adding a hub.

**Known limits with Firebase:**

* On Android, the Firebase SDK keeps its sign-in session in the app's private storage, not in the
  Keystore. The app turns off backups so it never leaves the phone. Moving it into the Keystore
  means replacing the SDK's sign-in with our own token handling: a later decision.
* The mock relay cannot revoke Firebase sessions or delete Firebase users (that needs the real
  relay with the Admin SDK). "Sign out of all phones" therefore ends hub access at once, but a
  phone stays signed in to Firebase until its token expires (at most an hour). Deleting the
  account deletes the Firebase user from the phone itself.

## Phase 2

All built against the mock hub (contract v1 draft 5, sections 7.6a to 7.12) and tested here:

| feature | where in the app | contract |
|---|---|---|
| Privacy mode | Camera settings › Camera on; dark tile on Home | 7.2 |
| Activity zones | Camera alerts › Activity zones (draw on the snapshot) | 7.2 |
| Two-way talk, siren, messages | Live view › Sound; Hub settings › Spoken messages | 7.6a |
| Activity log | Hub settings › Activity (owner and admins) | 7.8 |
| SIM data meter | Hub status › Mobile data | 7.9 |
| Firmware updates | Hub settings › Software updates | 7.10 |
| SMS fallback (capped at 10 a day) | Hub settings › Text messages (owner) | 7.11 |
| Arm by location | Hub settings › Arm when everyone leaves | 7.12 |
| Quick actions, Android widget | Long-press the app icon; Android home screen | – |

Tamil and Hindi are not included (English only, by decision).

**Needs a phone to try** (the plugins are native; tests here use stand-ins):

* Talk and listen (`flutter_webrtc` audio; on Wi-Fi the app switches from MJPEG to WebRTC for sound).
* Recording and playing spoken messages (`record`, `audioplayers`).
* Arm by location (`native_geofence`, `geolocator`): background location, and the geofence
  callback that runs with the app closed. Google Play needs a background-location declaration
  and a short video at submission; iOS asks for "Always".
* The Android widget (`SconceWidgetProvider.kt`, `home_widget`) and quick actions. The iOS widget
  needs WidgetKit in Xcode on a Mac.

## Phase 3

| feature | where | contract |
|---|---|---|
| Multi-camera grid (pictures every 2 s at home, 10 s away) | Home › See all cameras | – |
| Person, vehicle, animal labels (if the hub can tell) | alert titles, Events filter, Notifications › What movement alerts you | 7.4, 9 |
| Encrypted cloud backup of important clips (Cloudflare R2, opt-in, 1 GB a home) | Hub settings › Cloud backup | 5.6, 7.13 |
| iOS critical alerts (prepared; off until Apple approves) | Notifications › Break through silent mode | 9 |

**Cloud backup on R2:** create a bucket and an R2 API token (Object Read & Write, that bucket
only), then start the relay with `-r2-account <account ID> -r2-key-id <key ID>` and the secret in
the `R2_SECRET_ACCESS_KEY` environment variable (never on the command line). Without these the
mock keeps backups in its data folder. Clips are sealed with the home key on the hub, so R2 only
holds ciphertext. Deleting is real: un-marking, deleting, turning backup off or releasing the hub
removes the copies.

**Critical alerts:** apply to Apple first (`../docs/apple-critical-alerts.md` has the text), then
add the entitlement in Xcode and build with `--dart-define=CRITICAL_ALERTS=true`.

## Not done yet

* Trying Firebase sign-in and system notifications on a phone (the code is in; it needs your
  Firebase project, see above).
* iPhone: decrypting alerts in a notification service extension, and the home-screen widget
  (both need Xcode on a Mac).
* Trying Phase 2 and 3 on phones; the real R2 bucket; Apple's critical-alerts approval.
