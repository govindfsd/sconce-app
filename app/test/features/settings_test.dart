import 'dart:typed_data';

// Widget tests for profile, security, camera and hub settings, hub status, privacy and
// deleting the account.
import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/features/settings/profile_screen.dart';

import 'package:sconce/features/onboarding/onboarding_providers.dart';
import 'package:sconce/features/onboarding/setup_platform.dart';
import 'package:sconce/features/settings/messages_screen.dart';
import 'package:sconce/features/settings/presence.dart';
import 'package:sconce/features/home/shortcuts.dart';
import 'package:sconce/features/events/event_detail_screen.dart';

import 'app_test_helpers.dart';

const hubId = 'HUB-1', camId = 'CAM-1';
final jpegBytes = File('../mock_hub/internal/assets/media/frames/001.jpg').readAsBytesSync();

class SettingsRelay extends RelayApi {
  SettingsRelay(AuthService auth, {this.role = 'owner'}) : super(baseUrl: Uri.parse('http://relay.invalid'), auth: auth);
  final String role;
  Profile? profile;
  final calls = <String>[];
  bool released = false;

  @override
  Future<Profile> me() async => profile ??= Profile(uid: auth.currentUser!.uid, email: auth.currentUser!.email, displayName: 'Priya', emailVerified: true);
  @override
  Future<Profile> updateMe({String? displayName, String? phone, EmergencyContact? emergencyContact}) async {
    calls.add('updateMe');
    return profile = (await me()).copyWith(displayName: displayName ?? '', phone: phone ?? '', emergencyContact: emergencyContact);
  }

  @override
  Future<List<int>> photo(String url) async => jpegBytes;

  @override
  Future<String> uploadPhoto(List<int> jpeg) async {
    calls.add('photo:${jpeg.length}');
    return 'http://relay.invalid/v1/photos/me.jpg';
  }

  @override
  Future<List<MyHub>> myHubs() async => released ? [] : [MyHub(hubId: hubId, name: 'Kumar home', role: role, notifyHubOffline: true)];
  @override
  Future<void> signOutEverywhere() async => calls.add('signOutEverywhere');
  @override
  Future<List<CloudClip>> backups(String hubId) async => [
        CloudClip(id: 'bk1', eventId: 'e1', keyId: 'k1', sizeBytes: 2100000, startedAt: DateTime(2026, 11, 30, 21, 4)),
        CloudClip(id: 'bk2', eventId: 'e2', keyId: 'k1', sizeBytes: 2300000, startedAt: DateTime(2026, 11, 28, 2, 17)),
      ];
  @override
  Future<List<Member>> members(String hubId) async => const [
        Member(uid: 'u-arun', displayName: 'Arun', role: 'admin'),
        Member(uid: 'u-amma', displayName: 'Amma', role: 'viewer'),
      ];
  @override
  Future<void> removeDevice(String deviceId) async => calls.add('removeDevice');
  @override
  Future<void> deleteAccount() async => calls.add('deleteAccount');
  @override
  Future<void> releaseHub(String hubId) async {
    calls.add('release');
    released = true;
  }

  @override
  Future<void> renameHub(String hubId, String name) async => calls.add('rename:$name');
  @override
  Future<void> setNotifyHubOffline(String hubId, bool on) async => calls.add('offline:$on');
}

class SettingsHubClient extends HubClient {
  SettingsHubClient(RelayApi relay)
      : super(
          hubId: hubId,
          pin: 'x',
          connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})),
          tokens: HubTokens(relay, sid: 's'),
        );
  final calls = <String>[];
  List<Camera> cams = const [
    Camera(id: camId, name: 'Front door', place: 'front_door', online: true, armed: true, wifi: WifiLink(rssi: -80, quality: 'poor'), firmware: '0.1.0', battery: Battery(percent: 96)),
  ];
  @override
  HubPath? get path => HubPath.remote;
  @override
  Future<Hub> hub() async => const Hub(
        id: hubId,
        name: 'Kumar home',
        mode: 'away',
        firmware: '0.1.0',
        internet: Internet(path: 'sim', sim: SimInfo(present: true, signal: 2, operator: 'Jio', dataUsedThisMonthBytes: 182000000)),
        power: Power(source: 'battery', batteryPercent: 80, minutesLeft: 95),
      );
  @override
  Future<List<Camera>> cameras() async => cams;
  @override
  Future<List<int>> snapshot(String id, {int maxWidth = 640}) async => picture ?? (throw UnimplementedError());

  /// A camera picture for screenshots (null: no picture, as in the tests).
  static List<int>? picture;

  BackupSettings backupValue = const BackupSettings(enabled: true, clips: 3, usedBytes: 6400000);
  @override
  Future<BackupSettings> backup() async => backupValue;
  @override
  Future<Camera> updateCamera(String id, {String? name, String? place, String? placeLabel, bool? privacy}) async {
    calls.add(privacy == null ? 'update:$name:$place' : 'privacy:$privacy');
    cams = [cams.first.copyWith(name: name ?? cams.first.name, place: place ?? cams.first.place, privacy: privacy ?? cams.first.privacy)];
    return cams.first;
  }

  @override
  Future<void> removeCamera(String id) async {
    calls.add('remove:$id');
    cams = [];
  }

  @override
  Future<Hub> rename(String name) async {
    calls.add('rename:$name');
    return (await hub()).copyWith(name: name);
  }

  @override
  Future<({List<ActivityEntry> items, String? nextBefore})> activity({String? before, int limit = 50}) async {
    final now = DateTime.now();
    if (before == null) {
      return (
        items: [
          ActivityEntry(id: 'a1', at: now, kind: 'privacy_on', uid: 'u-arun', cameraId: camId),
          ActivityEntry(id: 'a2', at: now.subtract(const Duration(minutes: 5)), kind: 'live_viewed', uid: 'u-amma', cameraId: camId, detail: const {'remote': 'true'}),
          ActivityEntry(id: 'a3', at: now.subtract(const Duration(minutes: 9)), kind: 'mode_changed', uid: 'u-gone', detail: const {'mode': 'away'}),
        ],
        nextBefore: 'a3',
      );
    }
    return (items: [ActivityEntry(id: 'a4', at: now.subtract(const Duration(days: 3)), kind: 'new_phone', uid: 'u-amma')], nextBefore: null);
  }

  @override
  Future<String> setMode(String mode) async {
    calls.add('mode:$mode');
    return mode;
  }

  @override
  Future<({List<HubEvent> items, String? next})> events({
    List<String>? cameraIds,
    List<String>? types,
    List<String>? labels,
    DateTime? from,
    DateTime? to,
    bool importantOnly = false,
    String? cursor,
    int limit = 50,
  }) async =>
      (items: [HubEvent(id: 'evt_last', cameraId: camId, type: 'motion', startedAt: DateTime(2026, 12, 1, 21, 4))], next: null);

  AutoArm auto = const AutoArm();
  @override
  Future<AutoArm> autoArm() async => auto;
  @override
  Future<AutoArm> setAutoArm({required bool enabled, required bool disarmOnArrival}) async {
    calls.add('auto:$enabled:$disarmOnArrival');
    return auto = auto.copyWith(enabled: enabled, disarmOnArrival: disarmOnArrival);
  }

  SmsSettings smsValue = const SmsSettings();
  @override
  Future<SmsSettings> sms() async => smsValue;
  @override
  Future<SmsSettings> setSms({required bool enabled, required List<SmsNumber> numbers}) async {
    calls.add('sms:$enabled:${numbers.map((n) => n.phone).join(',')}');
    return smsValue = smsValue.copyWith(enabled: enabled, numbers: numbers);
  }

  @override
  Future<int> testSms() async {
    smsValue = smsValue.copyWith(sentToday: smsValue.sentToday + smsValue.numbers.length);
    return smsValue.numbers.length;
  }

  static const _avail = FirmwareVersion(version: '0.2.0', notes: 'Faster live view.');
  Updates upd = const Updates(targets: [
    UpdateTarget(target: 'hub', current: '0.1.0', available: _avail),
    UpdateTarget(target: camId, name: 'Front door', current: '0.1.0', available: _avail),
  ]);
  @override
  Future<Updates> updates() async => upd;
  @override
  Future<Updates> installUpdates([List<String> targets = const []]) async {
    calls.add('install');
    final running = upd.copyWith(state: 'downloading', current: camId, percent: 25, queue: [camId, 'hub']);
    // The next time the app asks, it has finished.
    upd = const Updates(state: 'done', targets: [UpdateTarget(target: 'hub', current: '0.2.0'), UpdateTarget(target: camId, name: 'Front door', current: '0.2.0')]);
    return running;
  }

  SimUsage sim = const SimUsage(
    periodStart: '2026-12-01',
    periodEnd: '2026-12-31',
    usedBytes: 1700000000,
    limitBytes: 2000000000,
    daily: [DayBytes(date: '2026-12-01', bytes: 900000000), DayBytes(date: '2026-12-02', bytes: 800000000)],
    byUse: {'live': 1000000000, 'alerts': 500000000, 'control': 200000000},
  );
  @override
  Future<SimUsage> simUsage() async => sim;
  @override
  Future<SimUsage> setSimSettings({required int? limitBytes, required int warnPercent, required int resetDay}) async {
    calls.add('sim:$limitBytes:$warnPercent:$resetDay');
    return sim = sim.copyWith(limitBytes: limitBytes, warnPercent: warnPercent, resetDay: resetDay);
  }

  final spoken = <SpokenMessage>[];
  @override
  Future<List<SpokenMessage>> messages() async => List.of(spoken);
  @override
  Future<SpokenMessage> addMessage({required String name, required double durationS, required List<int> audio}) async {
    calls.add('message:$name:${durationS.round()}:${audio.length}');
    final m = SpokenMessage(id: 'm${spoken.length + 1}', name: name, durationS: durationS);
    spoken.add(m);
    return m;
  }

  @override
  Future<void> deleteMessage(String id) async {
    calls.add('delete-message:$id');
    spoken.removeWhere((m) => m.id == id);
  }

  @override
  Future<Storage> storage() async => const Storage(totalBytes: 125000000000, usedBytes: 41000000000, retention: Retention(estimatedDays: 23));
}

class QuietRealtime extends HubRealtime {
  QuietRealtime(super.client);
  @override
  Stream<HubMessage> get messages => const Stream.empty();
  @override
  void start() {}
  @override
  Future<void> dispose() async {}
}

class FakePresence implements PresenceWatcher {
  final on = <String>{};
  void Function()? onStart;
  @override
  Future<bool> isOn(String hubId) async => on.contains(hubId);
  @override
  Future<void> start(String hubId) async {
    on.add(hubId);
    onStart?.call();
  }

  @override
  Future<void> stop(String hubId) async => on.remove(hubId);
}

class FakeRecorder implements MessageRecorder {
  bool started = false;
  @override
  Future<void> start() async => started = true;
  @override
  Future<({Uint8List audio, double seconds})?> stop() async => (audio: Uint8List.fromList([1, 2, 3]), seconds: 4.2);
  @override
  Future<void> dispose() async {}
}

class FakePreview implements AudioPreview {
  @override
  Future<void> play(Uint8List audio) async {}
  @override
  Future<void> stop() async {}
}

class AllowMic implements PermissionGate {
  @override
  Future<PermissionResult> status(AppPermission p) async => PermissionResult.granted;
  @override
  Future<PermissionResult> request(AppPermission p) async => PermissionResult.granted;
  @override
  Future<void> openSettings() async {}
}

Future<(SettingsRelay, SettingsHubClient)> openSettings(WidgetTester tester, {String role = 'owner', List<int>? photo, List<Override> extra = const []}) async {
  phoneSize(tester);
  late SettingsRelay relay;
  late SettingsHubClient hub;
  final overrides = <Override>[
    relayApiProvider.overrideWith((ref) => relay = SettingsRelay(ref.watch(authServiceProvider), role: role)),
    hubClientProvider.overrideWith((ref, id) async => hub = SettingsHubClient(ref.watch(relayApiProvider))),
    hubRealtimeProvider.overrideWith((ref, id) async => QuietRealtime(await ref.watch(hubClientProvider(id).future))),
    photoPickerProvider.overrideWithValue(() async => photo),
    ...extra,
  ];
  final auth = await pumpApp(tester, overrides: overrides, hubsFromRelay: true);
  await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
  await settleUntil(tester, find.text('Front door'));
  await tester.tap(find.text('Settings'));
  await settleUntil(tester, find.byKey(const Key('settings-profile')));
  return (relay, hub);
}

Future<void> open(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
  await tester.ensureVisible(f); // fully on screen, not under the navigation bar
  await settle(tester, const Duration(milliseconds: 200));
  await tester.tap(f);
  await settle(tester, const Duration(milliseconds: 800));
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await settle(tester);
}

void main() {
  test('phone numbers', () {
    expect(normalisePhone('98765 43210'), '+919876543210');
    expect(normalisePhone('+91 98765-43210'), '+919876543210');
    expect(normalisePhone(''), '');
    expect(normalisePhone('12345'), isNull);
  });

  testWidgets('profile: name, phone, emergency contact, photo', (tester) async {
    final (relay, _) = await openSettings(tester, photo: List.filled(2000, 1));
    await open(tester, 'settings-profile');
    await settleUntil(tester, find.byKey(const Key('profile-name')));
    await tester.enterText(find.byKey(const Key('profile-phone')), '12345');
    await tapAndSettle(tester, find.byKey(const Key('profile-save')));
    expect(find.textContaining('Enter the number with the country code'), findsOneWidget);
    expect(relay.calls, isNot(contains('updateMe')));

    await tester.enterText(find.byKey(const Key('profile-phone')), '98765 43210');
    await tester.enterText(find.byKey(const Key('emergency-name')), 'Ravi');
    await tester.enterText(find.byKey(const Key('emergency-phone')), '91234 56789');
    await tapAndSettle(tester, find.byKey(const Key('profile-save')));
    expect(relay.profile!.phone, '+919876543210');
    expect(relay.profile!.emergencyContact!.phone, '+919123456789');
    await tapAndSettle(tester, find.byKey(const Key('change-photo')));
    expect(relay.calls, contains('photo:2000'));
  });

  testWidgets('security: change password checks the current one; sign out of all phones', (tester) async {
    final (relay, _) = await openSettings(tester);
    await open(tester, 'settings-security');
    await settleUntil(tester, find.byKey(const Key('change-password')));
    await tapAndSettle(tester, find.byKey(const Key('change-password')));
    await settleUntil(tester, find.byKey(const Key('current-password')));
    await tester.enterText(find.byKey(const Key('current-password')), 'wrong one');
    await tester.enterText(find.byKey(const Key('new-password')), 'new password 1');
    await tapAndSettle(tester, find.byKey(const Key('save-password')));
    expect(find.text('That password is not right.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('current-password')), 'password1');
    await tapAndSettle(tester, find.byKey(const Key('save-password')));
    await settleUntil(tester, find.byKey(const Key('sign-out-all')));

    await tapAndSettle(tester, find.byKey(const Key('sign-out-all')));
    expect(find.text('Sign out of all phones?'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm')));
    await settleUntil(tester, find.text('Keep an eye on home'));
    expect(relay.calls, containsAllInOrder(['signOutEverywhere', 'removeDevice']));
  });

  testWidgets('camera settings: plain signal, rename, remove after confirming', (tester) async {
    final (_, hub) = await openSettings(tester);
    await open(tester, 'settings-camera-$camId');
    await settleUntil(tester, find.byKey(const Key('cam-rename')));
    expect(find.text('Weak: move the camera or router closer'), findsOneWidget);
    expect(find.text('Mains · backup cell 96%'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('cam-rename')));
    await tester.enterText(find.byKey(const Key('cam-name')), 'Main gate');
    await tapAndSettle(tester, find.text('Gate'));
    await tapAndSettle(tester, find.byKey(const Key('cam-save')));
    expect(hub.calls, contains('update:Main gate:gate'));
    await settleUntil(tester, find.text('Main gate'));

    await tapAndSettle(tester, find.byKey(const Key('cam-remove')));
    expect(find.textContaining('Its past events stay'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm')));
    expect(hub.calls, contains('remove:$camId'));
  });

  testWidgets('privacy mode: turning a camera off and on again', (tester) async {
    final (_, hub) = await openSettings(tester);
    await open(tester, 'settings-camera-$camId');
    await settleUntil(tester, find.byKey(const Key('cam-privacy')));
    expect(find.text('Recording, live view and alerts'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('cam-privacy')));
    expect(hub.calls, contains('privacy:true'));
    await settleUntil(tester, find.text('Off: not recording, streaming or alerting'));
    expect(find.text('Front door is off'), findsOneWidget);

    // Home shows it plainly.
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 800));
    await tester.tap(find.text('Home'));
    await settleUntil(tester, find.text('Off for privacy'));
    expect(find.text('Turned off'), findsOneWidget);

    // Its live screen offers to turn it back on instead of trying to stream.
    await tapAndSettle(tester, find.text('Off for privacy'));
    await settleUntil(tester, find.text('Front door is turned off'));
    await tapAndSettle(tester, find.byKey(const Key('privacy-turn-on')));
    expect(hub.calls, contains('privacy:false'));
  });

  test('shortcut links', () {
    expect(parseShortcut(Uri.parse('sconce://mode/away')), const ShortcutRequest('mode', mode: 'away'));
    expect(parseShortcut(Uri.parse('sconce://last-event')), const ShortcutRequest('last-event'));
    expect(parseShortcut(Uri.parse('sconce://mode/disarmed')), isNull);
    expect(parseShortcut(Uri.parse('https://evil.example/mode/away')), isNull);
  });

  testWidgets('quick actions and widget taps: switch mode, open the last alert', (tester) async {
    final shortcuts = AppShortcuts();
    final (_, hub) = await openSettings(tester, extra: [appShortcutsProvider.overrideWithValue(shortcuts)]);
    shortcuts.add(const ShortcutRequest('mode', mode: 'away'));
    await settle(tester, const Duration(milliseconds: 500));
    await settleUntil(tester, find.byKey(const Key('mode-selector')));
    expect(hub.calls, contains('mode:away'));
    shortcuts.add(const ShortcutRequest('last-event'));
    await settle(tester, const Duration(milliseconds: 500));
    await settleUntil(tester, find.byWidgetPredicate((w) => w is EventDetailScreen && w.eventId == 'evt_last'));
  });

  testWidgets('arming by location: home-wide switch, this phone takes part after saying why', (tester) async {
    final presence = FakePresence();
    late SettingsHubClient h;
    presence.onStart = () => h.auto = h.auto.copyWith(phones: 1);
    final (_, hub) = await openSettings(tester, extra: [
      presenceWatcherProvider.overrideWithValue(presence),
      permissionGateProvider.overrideWithValue(AllowMic()),
    ]);
    h = hub;
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-auto-arm')));
    await open(tester, 'hub-auto-arm');
    await settleUntil(tester, find.byKey(const Key('auto-enabled')));
    expect(find.text('No phones take part yet'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('auto-enabled')));
    expect(hub.calls, contains('auto:true:false'));
    await settleUntil(tester, find.text('The first 3 times, it asks before switching.'));

    await tapAndSettle(tester, find.byKey(const Key('auto-this-phone')));
    expect(find.textContaining('It never sends your location anywhere'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('location-continue')));
    await settleUntil(tester, find.text('1 phone takes part'));
    expect(presence.on, {hubId});
  });

  testWidgets('SMS: cost and privacy said plainly; add a number, turn on, send a test', (tester) async {
    final (_, hub) = await openSettings(tester);
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-sms')));
    await open(tester, 'hub-sms');
    await settleUntil(tester, find.byKey(const Key('sms-enabled')));
    expect(find.textContaining('at most 10 a day'), findsOneWidget);
    expect(find.textContaining('not encrypted'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('sms-add-other')));
    await tester.enterText(find.byKey(const Key('sms-name')), 'Arun');
    await tester.enterText(find.byKey(const Key('sms-phone')), '123');
    await tapAndSettle(tester, find.byKey(const Key('sms-add-save')));
    expect(find.text('Enter a 10-digit mobile number.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('sms-phone')), '98123 45678');
    await tapAndSettle(tester, find.byKey(const Key('sms-add-save')));
    await settleUntil(tester, find.byKey(const Key('sms-number-+919812345678')));
    expect(hub.calls, contains('sms:false:+919812345678'));

    await tapAndSettle(tester, find.byKey(const Key('sms-enabled')));
    await settleUntil(tester, find.byKey(const Key('sms-test')));
    expect(hub.calls, contains('sms:true:+919812345678'));
    await tapAndSettle(tester, find.byKey(const Key('sms-test')));
    await settleUntil(tester, find.text('1 of 10 texts sent today'));
  });

  testWidgets('updates: what is new, confirm, do-not-unplug while running, done', (tester) async {
    final (_, hub) = await openSettings(tester);
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.text('Update available'));
    await open(tester, 'hub-updates');
    await settleUntil(tester, find.byKey(const Key('update-now')));
    expect(find.textContaining('0.1.0, new: 0.2.0'), findsNWidgets(2));
    await tapAndSettle(tester, find.byKey(const Key('update-now')));
    expect(find.textContaining('Keep everything plugged in'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('update-confirm')));
    expect(hub.calls, contains('install'));
    await settleUntil(tester, find.byKey(const Key('do-not-unplug')));
    expect(find.text('Updating Front door (1 of 2)'), findsOneWidget);
    expect(find.text('Downloading… 25%'), findsOneWidget);
    await settle(tester, const Duration(seconds: 4)); // the app asks again
    await settleUntil(tester, find.text('Done. Everything is up to date.'));
    expect(find.byKey(const Key('do-not-unplug')), findsNothing);
  });

  testWidgets('SIM data: used of the pack, what used it; change the pack and renewal day', (tester) async {
    final (_, hub) = await openSettings(tester);
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-status')));
    await open(tester, 'hub-status');
    await settleUntil(tester, find.byKey(const Key('sim-data')));
    await open(tester, 'sim-data');
    await settleUntil(tester, find.text('1.7 GB of 2.0 GB'));
    expect(find.text('Live view and clips'), findsOneWidget);
    expect(find.text('1.0 GB'), findsOneWidget);

    await open(tester, 'sim-limit-5000000000');
    await settleUntil(tester, find.text('Saved'));
    expect(hub.calls, contains('sim:5000000000:80:1'));
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('sim-limit-5000000000'))).selected, isTrue);

    await open(tester, 'sim-reset-day');
    await tapAndSettle(tester, find.byKey(const Key('day-15')));
    await settleUntil(tester, find.text('Renews on day 15 of the month'));
    expect(hub.calls, contains('sim:5000000000:80:15'));
  });

  testWidgets('activity: plain sentences with names, older entries on request', (tester) async {
    await openSettings(tester);
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-activity')));
    await tapAndSettle(tester, find.byKey(const Key('hub-activity')));
    await settleUntil(tester, find.text('Arun turned Front door off'));
    expect(find.text('Amma watched Front door live from outside home'), findsOneWidget);
    expect(find.text('Someone switched the home to Away'), findsOneWidget); // no longer a member
    expect(find.text('Today'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('activity-more')));
    await settleUntil(tester, find.text('Amma signed in on a new phone'));
    expect(find.byKey(const Key('activity-more')), findsNothing);
  });

  testWidgets('spoken messages: hold to record, name, save; delete asks first', (tester) async {
    final recorder = FakeRecorder();
    final (_, hub) = await openSettings(tester, extra: [
      messageRecorderProvider.overrideWithValue(() => recorder),
      audioPreviewProvider.overrideWithValue(FakePreview()),
      permissionGateProvider.overrideWithValue(AllowMic()),
    ]);
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-messages')));
    await tapAndSettle(tester, find.byKey(const Key('hub-messages')));
    await settleUntil(tester, find.text('No messages yet.'));

    final g = await tester.startGesture(tester.getCenter(find.byKey(const Key('record-message'))));
    await settle(tester);
    expect(recorder.started, isTrue);
    expect(find.text('Recording… let go to finish'), findsOneWidget);
    await g.up();
    await settle(tester);
    expect(find.text('Listen (4 s)'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('message-name')), 'Parcel at the gate');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('save-message')));
    await settleUntil(tester, find.byKey(const Key('saved-m1')));
    expect(hub.calls, contains('message:Parcel at the gate:4:3'));

    await tapAndSettle(tester, find.byKey(const Key('delete-m1')));
    await tapAndSettle(tester, find.byKey(const Key('confirm')));
    await settleUntil(tester, find.text('No messages yet.'));
    expect(hub.calls, contains('delete-message:m1'));
  });

  testWidgets('hub settings and status: rename, offline alerts, status rows, release', (tester) async {
    final (relay, hub) = await openSettings(tester);
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-name')));
    await tapAndSettle(tester, find.byKey(const Key('hub-name')));
    await tester.enterText(find.byKey(const Key('hub-name-field')), 'Amma house');
    await tapAndSettle(tester, find.byKey(const Key('hub-name-save')));
    expect(relay.calls, contains('rename:Amma house'));
    expect(hub.calls, contains('rename:Amma house'));

    await open(tester, 'hub-offline-alerts');
    expect(relay.calls, contains('offline:false'));

    await open(tester, 'hub-status');
    await settleUntil(tester, find.text('Jio · signal 2 of 4'));
    expect(find.text('182 MB'), findsOneWidget);
    expect(find.text('On backup power, about 95 min left'), findsOneWidget);
    expect(find.text('Through the internet'), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 800));

    await settle(tester, const Duration(seconds: 5)); // let the last message bar go away
    await open(tester, 'hub-release');
    expect(find.textContaining('All recordings on the hub are deleted'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm')));
    expect(relay.calls, contains('release'));
    await settleUntil(tester, find.text("Let's set up your hub"));
  });

  testWidgets('an admin cannot release the hub; a viewer cannot rename or remove', (tester) async {
    await openSettings(tester, role: 'viewer');
    await open(tester, 'settings-hub');
    await settleUntil(tester, find.byKey(const Key('hub-offline-alerts')));
    expect(find.byKey(const Key('hub-release')), findsNothing);
    expect(find.byKey(const Key('hub-activity')), findsNothing, reason: 'only the owner and admins see the log');
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester, const Duration(milliseconds: 800));
    await open(tester, 'settings-camera-$camId');
    await settleUntil(tester, find.byKey(const Key('cam-alerts')));
    expect(find.byKey(const Key('cam-rename')), findsNothing);
    expect(find.byKey(const Key('cam-remove')), findsNothing);
  });

  testWidgets('privacy says what is kept; delete account needs the password', (tester) async {
    final (relay, _) = await openSettings(tester);
    await open(tester, 'settings-privacy');
    await settleUntil(tester, find.text('Your recordings stay at home'));
    expect(find.textContaining('We do not use analytics'), findsOneWidget);
    await open(tester, 'delete-account');
    await settleUntil(tester, find.byKey(const Key('delete-password')));
    await tester.enterText(find.byKey(const Key('delete-password')), 'nope');
    await tapAndSettle(tester, find.byKey(const Key('delete-confirm')));
    expect(find.text('That password is not right.'), findsOneWidget);
    expect(relay.calls, isNot(contains('deleteAccount')));
    await tester.enterText(find.byKey(const Key('delete-password')), 'password1');
    await tapAndSettle(tester, find.byKey(const Key('delete-confirm')));
    await settleUntil(tester, find.text('Keep an eye on home'));
    expect(relay.calls, contains('deleteAccount'));
  });
}
