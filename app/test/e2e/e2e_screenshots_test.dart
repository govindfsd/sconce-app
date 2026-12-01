// The end-to-end journey again, saving a PNG of each screen. Run only when asked:
//   SHOTS_DIR=/some/dir flutter test test/e2e/e2e_screenshots_test.dart
@Timeout(Duration(minutes: 5))
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sconce/app/app.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/app/router.dart';
import 'package:sconce/data/hub/hub_connection.dart';

import '../data/mock_hub_harness.dart';
import 'e2e_flow.dart';

Future<void> _loadFonts() async {
  final dir = '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts';
  Future<ByteData> f(String n) async => ByteData.sublistView(await File('$dir/$n').readAsBytes());
  // 'FlutterTest' is the test's fallback font (draws boxes): text styles without a family
  // (on a phone: the system font) use it, so it gets Roboto as well.
  for (final family in ['Roboto', 'FlutterTest']) {
    final loader = FontLoader(family);
    for (final n in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']) {
      loader.addFont(f(n));
    }
    await loader.load();
  }
  await (FontLoader('MaterialIcons')..addFont(f('MaterialIcons-Regular.otf'))).load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  final out = Platform.environment['SHOTS_DIR'];

  late MockHub mock;
  setUpAll(() async {
    if (out != null && await MockHub.available()) mock = await MockHub.start();
  });
  tearDownAll(() async {
    if (out != null) await mock.stop();
  });

  testWidgets('screens of the journey', (tester) async {
    if (out == null) return markTestSkipped('set SHOTS_DIR to save screenshots');
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    Directory(out).createSync(recursive: true);

    Future<void> shot(String name) async {
      // Real time for pictures to decode, then frames for transitions to finish.
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.runAsync(() async {
        final b = tester.renderObject<RenderRepaintBoundary>(find.byKey(e2eAppKey));
        final img = await b.toImage(pixelRatio: 1.5);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await runE2E(
      tester,
      mock: MockControl(mock.debug),
      onStep: shot,
      config: AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {'HUB-DEV001': LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
        setupUrl: mock.hubBase,
        setupBluetooth: false,
      ),
    );

    // The tabs after the journey.
    final router = ProviderScope.containerOf(tester.element(find.byType(SconceApp))).read(routerProvider);
    for (final (path, name) in [('/events', '19-events'), ('/settings', '20-settings')]) {
      router.go(path);
      await tester.pump(const Duration(seconds: 1));
      await shot(name);
    }

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(minutes: 1));
  });
}
