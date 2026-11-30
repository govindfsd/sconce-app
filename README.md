# Sconce

Mobile app (iOS and Android) for the Sconce home camera system. "Sconce" is a working name.

| path | what |
|---|---|
| `docs/api-contract.md` | the app ↔ hub ↔ relay contract; the hub team builds from this |
| `contract/fixtures/` | shared test vectors (arming and notification rules) |
| `mock_hub/` | mock hub and relay in one Go program; all app development runs against it |
| `app/` | the Flutter app; see `app/README.md` |

Start the mock: see `mock_hub/README.md`.
