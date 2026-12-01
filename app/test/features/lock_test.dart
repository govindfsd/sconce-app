// App lock end to end in the app: set up after the first sign-in, locked on the next start,
// wrong and right PIN, fingerprint, relock after 2 minutes away, Not now, forgot PIN.
import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/models/models.dart' hide Clip;
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/notifications/fcm_push.dart';
import 'package:sconce/features/notifications/system_notice.dart';

import 'app_test_helpers.dart';

Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.byKey(Key('pin-$d')));
    await settle(tester, const Duration(milliseconds: 100));
  }
  await settle(tester);
}

/// Signs up with lock setup showing, as on a new phone.
Future<MemorySecureStore> firstSignIn(WidgetTester tester, {FakeBiometrics? bio}) async {
  phoneSize(tester);
  final store = MemorySecureStore();
  final auth = await pumpApp(tester, lockAsked: false, store: store, biometrics: bio);
  await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
  await settleUntil(tester, find.byKey(const Key('lock-turn-on')));
  return store;
}

/// Starts the app again on the same phone (same secure storage).
Future<void> restart(WidgetTester tester, MemorySecureStore store, {FakeBiometrics? bio}) async {
  await tester.pumpWidget(const SizedBox());
  await pumpApp(tester, store: store, lockAsked: false, biometrics: bio);
  await settle(tester);
}

class QuietHubRealtime extends HubRealtime {
  QuietHubRealtime(super.client);
  @override
  Stream<HubMessage> get messages => const Stream.empty();
  @override
  void start() {}
  @override
  Future<void> dispose() async {}
}

void main() {
  lockedNotificationTests();
  testWidgets('first sign-in: turn on, choose a PIN twice (mismatch explained), then home', (tester) async {
    final bio = FakeBiometrics();
    await firstSignIn(tester, bio: bio);
    expect(find.text('Use your fingerprint or face to open Sconce'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lock-turn-on')));
    await settleUntil(tester, find.textContaining('Choose a 4-digit PIN'));
    expect(bio.prompts, 1); // biometrics confirmed working first

    await enterPin(tester, '2580');
    expect(find.text('Enter the same PIN again.'), findsOneWidget);
    await enterPin(tester, '2581');
    expect(find.text('The PINs did not match. Choose a PIN again.'), findsOneWidget);
    await enterPin(tester, '2580');
    await enterPin(tester, '2580');
    await settleUntil(tester, find.text("Let's set up your hub"));
  });

  testWidgets('next start is locked; wrong PIN explained; right PIN opens the app', (tester) async {
    final store = await firstSignIn(tester, bio: FakeBiometrics(has: false));
    expect(find.text('Use a PIN to open Sconce'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lock-turn-on')));
    await settleUntil(tester, find.byKey(const Key('pin-1')));
    await enterPin(tester, '1357');
    await enterPin(tester, '1357');
    await settleUntil(tester, find.text("Let's set up your hub"));

    await restart(tester, store, bio: FakeBiometrics(has: false));
    await settleUntil(tester, find.text('Sconce is locked'));
    expect(find.text('Enter your PIN'), findsOneWidget);
    await enterPin(tester, '0000');
    expect(find.text('That PIN is not right.'), findsOneWidget);
    await enterPin(tester, '1357');
    expect(find.text('Sconce is locked'), findsNothing);
    expect(find.text("Let's set up your hub"), findsOneWidget);
  });

  testWidgets('fingerprint unlocks without the PIN; relocks after 2 minutes away, not after 1', (tester) async {
    final bio = FakeBiometrics();
    final store = await firstSignIn(tester, bio: bio);
    await tester.tap(find.byKey(const Key('lock-turn-on')));
    await settleUntil(tester, find.byKey(const Key('pin-1')));
    await enterPin(tester, '2468');
    await enterPin(tester, '2468');
    await settleUntil(tester, find.text("Let's set up your hub"));

    await restart(tester, store, bio: bio);
    await settleUntil(tester, find.text("Let's set up your hub"));
    expect(find.text('Sconce is locked'), findsNothing); // fingerprint accepted at once

    void away(Duration d) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    }

    void back() {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    bio.succeeds = false;
    away(const Duration(minutes: 1));
    await settle(tester, const Duration(minutes: 1));
    back();
    await settle(tester);
    expect(find.text('Sconce is locked'), findsNothing);

    away(const Duration(minutes: 3));
    await settle(tester, const Duration(minutes: 3));
    back();
    await settleUntil(tester, find.text('Sconce is locked'));
    bio.succeeds = true;
    await tester.tap(find.byKey(const Key('use-biometrics')));
    await settle(tester);
    expect(find.text('Sconce is locked'), findsNothing);
  });

  testWidgets('"Not now" skips the lock, and it is not asked again', (tester) async {
    final store = await firstSignIn(tester);
    await tester.tap(find.byKey(const Key('lock-not-now')));
    await settleUntil(tester, find.text("Let's set up your hub"));
    await restart(tester, store);
    await settleUntil(tester, find.text("Let's set up your hub"));
    expect(find.text('Sconce is locked'), findsNothing);
    expect(find.byKey(const Key('lock-turn-on')), findsNothing);
  });

  testWidgets('forgot PIN signs out', (tester) async {
    final store = await firstSignIn(tester, bio: FakeBiometrics(has: false));
    await tester.tap(find.byKey(const Key('lock-turn-on')));
    await settleUntil(tester, find.byKey(const Key('pin-1')));
    await enterPin(tester, '1357');
    await enterPin(tester, '1357');
    await restart(tester, store, bio: FakeBiometrics(has: false));
    await settleUntil(tester, find.byKey(const Key('forgot-pin')));
    await tester.tap(find.byKey(const Key('forgot-pin')));
    await settleUntil(tester, find.text('Keep an eye on home'));
    expect(store.data.keys.where((k) => k.startsWith('lock.')), isEmpty);
  });
}

/// Hands notification taps to the app as the phone would.
class TapNotifications extends SystemNotifications {
  final c = StreamController<NotificationTarget>.broadcast();
  @override
  Stream<NotificationTarget> get taps => c.stream;
}

class ModeHub extends HubClient {
  ModeHub(RelayApi relay)
      : super(hubId: 'HUB-1', pin: 'x', connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})), tokens: HubTokens(relay, sid: 's'));
  final modeCalls = <String>[];
  @override
  Future<String> setMode(String mode) async {
    modeCalls.add(mode);
    return mode;
  }

  @override
  Future<Hub> hub() async => const Hub(id: 'HUB-1', name: 'Home', mode: 'home');
  @override
  Future<List<Camera>> cameras() async => const [];
}

void lockedNotificationTests() {
  testWidgets('a notification\'s Switch to Away waits for the PIN', (tester) async {
    final notifications = TapNotifications();
    late ModeHub hub;
    final overrides = <Override>[
      systemNotificationsProvider.overrideWithValue(notifications),
      hubClientProvider.overrideWith((ref, id) async => hub = ModeHub(ref.watch(relayApiProvider))),
      hubRealtimeProvider.overrideWith((ref, id) async => QuietHubRealtime(await ref.watch(hubClientProvider(id).future))),
    ];
    phoneSize(tester);
    final store = MemorySecureStore();
    final auth = await pumpApp(tester, lockAsked: false, store: store, biometrics: FakeBiometrics(has: false), hubs: const [MyHub(hubId: 'HUB-1', name: 'Home', role: 'owner')], overrides: overrides);
    await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
    await settleUntil(tester, find.byKey(const Key('lock-turn-on')));
    await tester.tap(find.byKey(const Key('lock-turn-on')));
    await settleUntil(tester, find.byKey(const Key('pin-1')));
    await enterPin(tester, '1357');
    await enterPin(tester, '1357');
    await settle(tester);

    // Locked again (as after a restart), then the notification button is pressed.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, store: store, lockAsked: false, biometrics: FakeBiometrics(has: false), hubs: const [MyHub(hubId: 'HUB-1', name: 'Home', role: 'owner')], overrides: overrides);
    await settleUntil(tester, find.text('Sconce is locked'));
    notifications.c.add(const NotificationTarget(route: '/home', hubId: 'HUB-1', action: 'away', askAway: true));
    await settle(tester, const Duration(seconds: 1));
    expect(hub.modeCalls, isEmpty, reason: 'nothing changes at home while the phone is locked');
    await enterPin(tester, '1357');
    await settle(tester, const Duration(seconds: 1));
    expect(hub.modeCalls, ['away']);
  });
}
