// The end-to-end run on a phone or emulator, against the mock hub running on a computer.
// Use tool/e2e_device.sh, which starts the mock and passes these values:
//   --dart-define=MOCK_HOST=<computer address the phone can reach>
//   --dart-define=MOCK_HUB_PORT=8443 --dart-define=MOCK_RELAY_PORT=8080 --dart-define=MOCK_DEBUG_PORT=8099
// Permission prompts are answered by the test (the run checks the app, not the phone's dialogs).
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/hub/hub_connection.dart';

import '../test/e2e/e2e_flow.dart';

const host = String.fromEnvironment('MOCK_HOST', defaultValue: '10.0.2.2');
const hubPort = int.fromEnvironment('MOCK_HUB_PORT', defaultValue: 8443);
const relayPort = int.fromEnvironment('MOCK_RELAY_PORT', defaultValue: 8080);
const debugPort = int.fromEnvironment('MOCK_DEBUG_PORT', defaultValue: 8099);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up, add hub, add camera, event notification, open clip, live view', (tester) async {
    await runE2E(
      tester,
      mock: MockControl(Uri.parse('http://$host:$debugPort')),
      config: AppConfig(
        relayUrl: Uri.parse('http://$host:$relayPort'),
        fixedHubs: {'HUB-DEV001': LocalAddress(host, hubPort)},
        devAuth: true,
        useMdns: false,
        setupUrl: Uri.parse('https://$host:$hubPort'),
        setupBluetooth: false,
      ),
    );
  }, timeout: const Timeout(Duration(minutes: 4)));
}
