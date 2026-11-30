// The end-to-end run here, with `flutter test`: starts the Go mock and lets the app use the
// real network to reach it. Skipped when Go is not installed.
@Timeout(Duration(minutes: 4))
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size, SizedBox;
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/hub/hub_connection.dart';

import '../data/mock_hub_harness.dart';
import 'e2e_flow.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Widget tests block real HTTP by default; this run is about the real thing.
  HttpOverrides.global = null;

  late MockHub mock;
  late bool skip;
  setUpAll(() async {
    skip = !await MockHub.available();
    if (!skip) mock = await MockHub.start();
  });
  tearDownAll(() async {
    if (!skip) await mock.stop();
  });

  testWidgets('sign up, add hub, add camera, event notification, open clip, live view', (tester) async {
    if (skip) return markTestSkipped('Go is not installed');
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await runE2E(
      tester,
      mock: MockControl(mock.debug),
      config: AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {'HUB-DEV001': LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
        setupUrl: mock.hubBase,
        setupBluetooth: false,
      ),
    );
    // Leave the app so its timers and sockets close before the mock stops.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    // Reconnect back-offs that were waiting when the app closed run out and stop.
    await tester.pump(const Duration(minutes: 1));
  });
}
