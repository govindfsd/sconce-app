# Sconce app (Flutter)

iOS 15+ and Android 8+ (API 26) from one codebase. Talks to the hub through one interface,
whether that is the mock, a hub on the home network, or a hub through the relay.

## Run it against the mock hub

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
   flutter run --dart-define=RELAY_URL=http://192.168.1.20:8080 --dart-define=LOCAL_HUBS=HUB-DEV001=192.168.1.20:8443
   ```

   Leave out `LOCAL_HUBS` to let the app find the hub by mDNS, or set it to nothing to force the relay path.

3. Create any account (dev sign-in: no Firebase needed). An email containing `unverified`
   stays unverified, to try the "check your email" screen.

| `--dart-define` | default | meaning |
|---|---|---|
| `RELAY_URL` | `http://10.0.2.2:8080` | relay base URL |
| `LOCAL_HUBS` | `HUB-DEV001=10.0.2.2:8443` | where to find hubs without mDNS (emulators can't see it) |
| `AUTH` | `dev` | `dev` = dev sign-in against the mock relay. Firebase is not wired in yet |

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
* `test/features/`: widget tests for sign-in and the home screen.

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

## Not done yet

Hub and camera onboarding screens, live view, events, alert settings, sharing, settings,
app lock, Firebase sign-in and push, Bluetooth setup. See the plan in the project brief.
