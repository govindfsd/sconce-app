import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/app.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/core/theme/theme.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/lock/app_lock.dart';
import 'package:sconce/features/notifications/push.dart';
import 'package:sconce/features/sharing/sharing_controller.dart';
import 'package:sconce/l10n/gen/app_localizations.dart';

final testConfig = AppConfig(relayUrl: Uri.parse('http://relay.invalid'), fixedHubs: {}, devAuth: true, useMdns: false, setupUrl: Uri.parse('https://hub.invalid'));

/// Invites for the signed-in account, held in memory.
class MemoryInvites extends MyInvitesController {
  MemoryInvites(this.list);
  final List<Invite> list;
  final accepted = <String>[];
  @override
  Future<List<Invite>> build() async => List.of(list);
  @override
  Future<MyHub> accept(String inviteId) async {
    accepted.add(inviteId);
    final inv = list.firstWhere((i) => i.id == inviteId);
    list.remove(inv);
    ref.invalidateSelf();
    return MyHub(hubId: inv.hubId, name: inv.hubName, role: inv.role);
  }

  @override
  Future<void> decline(String inviteId) async {
    list.removeWhere((i) => i.id == inviteId);
    ref.invalidateSelf();
  }
}

/// Pushes for tests: [send] delivers a data message as FCM or the mock would.
class FakePushReceiver implements PushReceiver {
  final _c = StreamController<Map<String, String>>.broadcast();
  void send(Map<String, String> data) => _c.add(data);
  @override
  Stream<Map<String, String>> get messages => _c.stream;
  @override
  void start() {}
  @override
  Future<void> stop() async {}
  @override
  Future<String> token(String installId) async => 'test-$installId';
  @override
  Stream<void> get tokenChanges => const Stream.empty();
}

/// Fingerprint / face for tests.
class FakeBiometrics implements Biometrics {
  FakeBiometrics({this.has = true, this.succeeds = true});
  bool has, succeeds;
  int prompts = 0;
  @override
  Future<bool> available() async => has;
  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return succeeds;
  }
}

/// The whole app with dev sign-in and a fixed list of hubs (no network).
/// [lockAsked] false shows the "lock the app" screen after signing in, as on a new phone.
Future<DevAuthService> pumpApp(
  WidgetTester tester, {
  List<MyHub> hubs = const [],
  List<Override> overrides = const [],
  MemoryInvites? invites,
  bool lockAsked = true,
  MemorySecureStore? store,
  Biometrics? biometrics,
  bool hubsFromRelay = false,
  PushReceiver? push,
}) async {
  store ??= MemorySecureStore();
  if (lockAsked) store.data['lock.asked'] = '1';
  final auth = DevAuthService(store);
  await auth.init();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(testConfig),
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue('test-install'),
      if (!hubsFromRelay)
        myHubsProvider.overrideWith((ref) async {
          final u = await ref.watch(authUserProvider.future);
          return u == null ? const [] : hubs;
        }),
      myInvitesProvider.overrideWith(() => invites ?? MemoryInvites([])),
      biometricsProvider.overrideWithValue(biometrics ?? FakeBiometrics()),
      pushReceiverProvider.overrideWithValue(push ?? FakePushReceiver()),
      ...overrides,
    ],
    child: const SconceApp(),
  ));
  await tester.pumpAndSettle();
  return auth;
}

/// A single widget inside the app's theme and strings.
Widget wrap(Widget child, {Brightness brightness = Brightness.light}) => MaterialApp(
      theme: brightness == Brightness.light ? lightTheme : darkTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

/// Advances both clocks: Riverpod finishes some provider futures on the real event loop,
/// which the widget-test fake clock alone does not run.
Future<void> settle(WidgetTester tester, [Duration d = const Duration(milliseconds: 300)]) async {
  final steps = (d.inMilliseconds / 100).ceil().clamp(1, 1000);
  for (var i = 0; i < steps; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await tester.pump(Duration(milliseconds: d.inMilliseconds ~/ steps));
  }
}

/// Settles until [finder] matches, failing with what is on screen.
Future<void> settleUntil(WidgetTester tester, Finder finder, {int max = 40}) async {
  for (var i = 0; i < max; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await settle(tester, const Duration(milliseconds: 100));
  }
  final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().toList();
  throw TestFailure('not found: $finder\nOn screen: $texts');
}

/// A typical phone: 360 × 800 logical pixels.
void phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
