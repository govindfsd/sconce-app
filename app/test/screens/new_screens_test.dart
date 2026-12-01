// Screenshots of the Phase 2 and 3 screens with sample data (run only when asked):
//   SHOTS_DIR=/some/dir flutter test test/screens/new_screens_test.dart
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/app.dart';
import 'package:sconce/app/router.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/features/home/home_controller.dart';
import 'package:sconce/features/notifications/fcm_push.dart' show criticalAlertsProvider;
import 'package:sconce/features/onboarding/onboarding_providers.dart';
import 'package:sconce/features/settings/presence.dart';

import '../features/alerts_test.dart' as at;
import '../features/app_test_helpers.dart';
import '../features/live_view_test.dart' as lt;
import '../features/settings_test.dart' as st;

final out = Platform.environment['SHOTS_DIR'];
final jpeg = File('../mock_hub/internal/assets/media/frames/001.jpg').readAsBytesSync();

Future<void> _fonts() async {
  final dir = '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts';
  Future<ByteData> f(String n) async => ByteData.sublistView(await File('$dir/$n').readAsBytes());
  for (final family in ['Roboto', 'FlutterTest']) {
    final loader = FontLoader(family);
    for (final n in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']) {
      loader.addFont(f(n));
    }
    await loader.load();
  }
  await (FontLoader('MaterialIcons')..addFont(f('MaterialIcons-Regular.otf'))).load();
}

Future<void> shot(WidgetTester tester, String name) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.first;
    // The root layer is in physical pixels (the view's scale is applied below it).
    final dpr = tester.view.devicePixelRatio;
    final img = await (view.debugLayer! as OffsetLayer).toImage(Offset.zero & (view.size * dpr), pixelRatio: 2 / dpr);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> go(WidgetTester tester, String path) async {
  unawaited(ProviderScope.containerOf(tester.element(find.byType(SconceApp))).read(routerProvider).push(path));
  await settle(tester, const Duration(milliseconds: 800));
}

Future<void> scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
  await settle(tester);
}

void main() {
  setUpAll(() async {
    if (out != null) Directory(out!).createSync(recursive: true);
  });

  testWidgets('settings screens', (tester) async {
    if (out == null) return markTestSkipped('set SHOTS_DIR');
    await tester.runAsync(_fonts);
    st.SettingsHubClient.picture = jpeg;
    final presence = st.FakePresence()..on.add(st.hubId);
    final (_, hub) = await st.openSettings(tester, extra: [
      presenceWatcherProvider.overrideWithValue(presence),
      permissionGateProvider.overrideWithValue(st.AllowMic()),
    ]);
    hub.auto = const AutoArm(enabled: true, confirmationsLeft: 2, phones: 3);
    hub.smsValue = const SmsSettings(enabled: true, numbers: [SmsNumber(name: 'Priya', phone: '+919876543210'), SmsNumber(name: 'Arun (emergency)', phone: '+919812345678')], sentToday: 2);
    hub.spoken.addAll(const [SpokenMessage(id: 'm1', name: 'Parcel at the gate', durationS: 4), SpokenMessage(id: 'm2', name: 'Please wait, coming', durationS: 3)]);

    await st.open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-activity')));
    await shot(tester, '01-hub-settings');
    await scrollTo(tester, find.byKey(const Key('hub-release')));
    await shot(tester, '02-hub-settings-more');

    for (final (path, name) in [
      ('/settings/activity/${st.hubId}', '03-activity'),
      ('/settings/sim/${st.hubId}', '04-sim-data'),
      ('/settings/updates/${st.hubId}', '05-updates'),
      ('/settings/sms/${st.hubId}', '07-sms'),
      ('/settings/auto-arm/${st.hubId}', '08-arm-by-location'),
      ('/settings/messages/${st.hubId}', '09-spoken-messages'),
      ('/settings/backup/${st.hubId}', '10-cloud-backup'),
    ]) {
      await go(tester, path);
      await shot(tester, name);
      if (name == '05-updates') {
        await st.tapAndSettle(tester, find.byKey(const Key('update-now')));
        await st.tapAndSettle(tester, find.byKey(const Key('update-confirm')));
        await shot(tester, '06-update-running');
      }
      await tester.tap(find.byTooltip('Back').last);
      await settle(tester, const Duration(milliseconds: 800));
    }

    // Privacy mode, then the grid with three cameras.
    await go(tester, '/settings/camera/${st.hubId}/${st.camId}');
    await shot(tester, '11-camera-settings');
    await st.tapAndSettle(tester, find.byKey(const Key('cam-privacy')));
    await shot(tester, '12-camera-off');
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 800));
    ProviderScope.containerOf(tester.element(find.byType(SconceApp))).read(routerProvider).go('/home');
    await settle(tester, const Duration(seconds: 1));
    await shot(tester, '13-home-camera-off');
    await st.tapAndSettle(tester, find.text('Off for privacy'));
    await shot(tester, '14-live-camera-off');
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 800));

    hub.cams = [
      hub.cams.first.copyWith(privacy: false),
      const Camera(id: 'CAM-2', name: 'Gate', place: 'gate', online: true, armed: true),
      const Camera(id: 'CAM-3', name: 'Garden', place: 'garden', online: true, armed: false),
    ];
    ProviderScope.containerOf(tester.element(find.byType(SconceApp))).invalidate(homeProvider(st.hubId));
    await settle(tester, const Duration(seconds: 1));
    await shot(tester, '15-home-see-all');
    await go(tester, '/grid/${st.hubId}');
    await settle(tester, const Duration(seconds: 1));
    await shot(tester, '16-all-cameras');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('alert screens: zones, labels, critical', (tester) async {
    if (out == null) return markTestSkipped('set SHOTS_DIR');
    await tester.runAsync(_fonts);
    at.SettingsHub.picture = jpeg;
    final client = await at.openSettings(tester, extra: [criticalAlertsProvider.overrideWithValue(() async => true)]);
    client.labels = const ['person', 'vehicle', 'animal'];
    client.prefs = client.prefs.copyWith(labels: const {'person': true, 'vehicle': true, 'animal': false});
    client.alertsValue = const Alerts(zones: [
      Zone(id: 'z1', name: 'Gate and path', kind: 'alert', points: [[0.05, 0.25], [0.55, 0.2], [0.6, 0.95], [0.08, 0.95]]),
      Zone(id: 'z2', name: 'Road', kind: 'ignore', points: [[0.62, 0.55], [1.0, 0.5], [1.0, 1.0], [0.66, 1.0]]),
    ]);
    await at.tapAndSettle(tester, find.byKey(const Key('settings-camera-${at.camId}')));
    await settleUntil(tester, find.byKey(const Key('cam-alerts')));
    await at.tapAndSettle(tester, find.byKey(const Key('cam-alerts')));
    await settleUntil(tester, find.byKey(const Key('zones')));
    await shot(tester, '17-camera-alerts');
    await at.tapAndSettle(tester, find.byKey(const Key('zones')));
    await settleUntil(tester, find.byKey(const Key('zone-add')));
    await shot(tester, '18-activity-zones');
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 600));
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 600));
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 600));
    await at.tapAndSettle(tester, find.byKey(const Key('settings-notifications')));
    await settleUntil(tester, find.byKey(const Key('type-motion')));
    await scrollTo(tester, find.byKey(const Key('critical')));
    await shot(tester, '19-what-alerts-you');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('live view sound', (tester) async {
    if (out == null) return markTestSkipped('set SHOTS_DIR');
    await tester.runAsync(_fonts);
    final (script, _) = await lt.openLive(tester);
    script.current!.frame();
    await tester.pump();
    await scrollTo(tester, find.byKey(const Key('sound-on')));
    await tester.tap(find.byKey(const Key('sound-on')));
    await lt.advance(tester, const Duration(milliseconds: 300));
    script.current!.frame();
    await tester.pump();
    await scrollTo(tester, find.byKey(const Key('siren')));
    await shot(tester, '20-live-sound');
    await tester.tap(find.byKey(const Key('siren')));
    await lt.advance(tester);
    await shot(tester, '21-siren-confirm');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}
