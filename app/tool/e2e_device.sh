#!/usr/bin/env bash
# Runs the end-to-end test on a connected phone or a running emulator, against a fresh mock hub.
#
#   tool/e2e_device.sh                 # Android emulator (it reaches this computer as 10.0.2.2)
#   tool/e2e_device.sh 192.168.1.20    # a real phone on the same Wi-Fi as this computer
#   DEVICE=<id> tool/e2e_device.sh ... # pick a device (flutter devices lists them)
#
# Needs Go (for the mock) and Flutter with a device available.
set -euo pipefail
cd "$(dirname "$0")/.."
host="${1:-10.0.2.2}"
data="$(mktemp -d)"
trap 'kill "${mock_pid:-0}" 2>/dev/null || true; rm -rf "$data"' EXIT

echo "Starting the mock hub (state in $data)…"
(cd ../mock_hub && go run . -data "$data" -public-host "$host" -mdns=false -event-interval 0 -setup-step-delay 300ms -adopt-delay 1s -ice "") &
mock_pid=$!
for _ in $(seq 1 60); do
  curl -fs http://127.0.0.1:8099/debug/state >/dev/null 2>&1 && break
  sleep 0.5
done

flutter test integration_test/e2e_test.dart ${DEVICE:+-d "$DEVICE"} \
  --dart-define=MOCK_HOST="$host" \
  --dart-define=MOCK_HUB_PORT=8443 --dart-define=MOCK_RELAY_PORT=8080 --dart-define=MOCK_DEBUG_PORT=8099
