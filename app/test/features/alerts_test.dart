// Widget tests for alert settings (the brief asks for these): notifications and quiet hours,
// a camera's alerts and the reason line, the schedule editor, modes, viewers, sign out.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';

import 'package:sconce/features/notifications/fcm_push.dart' show criticalAlertsProvider;

import 'app_test_helpers.dart';

const hubId = 'HUB-1', camId = 'CAM-1';

class SettingsHub extends HubClient {
  SettingsHub(RelayApi relay, {this.person = false})
      : super(
          hubId: hubId,
          pin: 'x',
          connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})),
          tokens: HubTokens(relay, sid: 's'),
        );
  final bool person;
  NotificationPrefs prefs = NotificationPrefs(types: {for (final t in notificationTypes) t: true});
  Alerts alertsValue = const Alerts();
  Modes modesValue = const Modes(away: ModeList(cameraIds: [camId]), night: ModeList(cameraIds: [camId]));
  final snoozed = <int>[];
  final modeWrites = <(String, List<String>)>[];
  bool failAlerts = false;

  @override
  HubPath? get path => HubPath.local;
  @override
  Future<Hub> hub() async => Hub(id: hubId, name: 'Home', mode: 'away', features: Features(person: person, labels: labels));
  List<String> labels = const [];
  @override
  Future<List<Camera>> cameras() async => const [Camera(id: camId, name: 'Front door', online: true, armed: true)];
  @override
  Future<Camera> camera(String id) async => const Camera(id: camId, name: 'Front door', online: true, armed: true);
  @override
  Future<List<int>> snapshot(String id, {int maxWidth = 640}) async => picture ?? (throw ApiError('CAMERA_OFFLINE'));

  /// A camera picture for screenshots (null: offline, as in the tests).
  static List<int>? picture;
  @override
  Future<NotificationPrefs> notificationPrefs() async => prefs;
  @override
  Future<NotificationPrefs> setNotificationPrefs(NotificationPrefs p) async => prefs = p;
  @override
  Future<Alerts> alerts(String id) async => alertsValue;
  @override
  Future<Alerts> setAlerts(String id, Alerts a) async {
    if (failAlerts) throw ApiError(ApiError.network);
    return alertsValue = a;
  }

  @override
  Future<Modes> modes() async => modesValue;
  @override
  Future<void> setModeCameras(String mode, List<String> cameraIds) async => modeWrites.add((mode, cameraIds));
  @override
  Future<List<Snooze>> snoozes() async => const [];
  @override
  Future<DateTime?> snooze(String id, int minutes) async {
    snoozed.add(minutes);
    return minutes == 0 ? null : DateTime.now().add(Duration(minutes: minutes));
  }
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

Future<SettingsHub> openSettings(WidgetTester tester, {String role = 'owner', bool person = false, List<Override> extra = const []}) async {
  phoneSize(tester);
  late SettingsHub client;
  final overrides = <Override>[
    hubClientProvider.overrideWith((ref, id) async => client = SettingsHub(ref.watch(relayApiProvider), person: person)),
    hubRealtimeProvider.overrideWith((ref, id) async => QuietRealtime(await ref.watch(hubClientProvider(id).future))),
    ...extra,
  ];
  final auth = await pumpApp(tester, hubs: [MyHub(hubId: hubId, name: 'Home', role: role)], overrides: overrides);
  await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
  await settleUntil(tester, find.text('Front door'));
  await tester.tap(find.text('Settings'));
  await settleUntil(tester, find.byKey(const Key('settings-notifications')));
  return client;
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await settle(tester);
}

bool switchValue(WidgetTester tester, String key) => tester.widget<SwitchListTile>(find.byKey(Key(key))).value;

void main() {
  testWidgets('notifications: types switch off and on; quiet hours explain what still alerts', (tester) async {
    final client = await openSettings(tester);
    await tapAndSettle(tester, find.byKey(const Key('settings-notifications')));
    await settleUntil(tester, find.byKey(const Key('type-motion')));
    expect(find.byKey(const Key('type-person')), findsNothing); // hub cannot tell people apart
    expect(find.textContaining('do not change what others'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('type-motion')));
    expect(client.prefs.types['motion'], isFalse);
    expect(switchValue(tester, 'type-motion'), isFalse);

    expect(find.byKey(const Key('quiet-from')), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('quiet-hours')));
    expect(client.prefs.quietHours.enabled, isTrue);
    expect(find.byKey(const Key('quiet-from')), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Even during quiet hours you are still told'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.textContaining('Even during quiet hours you are still told'), findsOneWidget);
  });

  testWidgets('critical alerts: hidden until built for them; asks iOS first; saved only if allowed', (tester) async {
    var allow = false, asked = 0;
    final client = await openSettings(tester, extra: [
      criticalAlertsProvider.overrideWithValue(() async {
        asked++;
        return allow;
      }),
    ]);
    await tapAndSettle(tester, find.byKey(const Key('settings-notifications')));
    await settleUntil(tester, find.byKey(const Key('type-motion')));
    await tester.scrollUntilVisible(find.byKey(const Key('critical')), 200, scrollable: find.byType(Scrollable).last);
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('critical')));
    expect(asked, 1);
    expect(client.prefs.critical, isFalse, reason: 'iOS said no');
    allow = true;
    await tapAndSettle(tester, find.byKey(const Key('critical')));
    expect(client.prefs.critical, isTrue);
  });

  testWidgets('critical alerts: no switch in a normal build', (tester) async {
    await openSettings(tester);
    await tapAndSettle(tester, find.byKey(const Key('settings-notifications')));
    await settleUntil(tester, find.byKey(const Key('type-motion')));
    await tester.scrollUntilVisible(find.byKey(const Key('quiet-hours')), 200, scrollable: find.byType(Scrollable).last);
    expect(find.byKey(const Key('critical')), findsNothing);
  });

  testWidgets('labels: the hub recognises things; animals start off; choices save', (tester) async {
    late SettingsHub client;
    final c0 = await openSettings(tester);
    client = c0;
    client.labels = const ['person', 'vehicle', 'animal'];
    client.prefs = client.prefs.copyWith(labels: const {'person': true, 'vehicle': true, 'animal': false});
    await tapAndSettle(tester, find.byKey(const Key('settings-notifications')));
    await settleUntil(tester, find.byKey(const Key('type-motion')));
    await tester.scrollUntilVisible(find.byKey(const Key('label-animal')), 200, scrollable: find.byType(Scrollable).last);
    await settle(tester);
    expect(find.text('What movement alerts you'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byKey(const Key('label-animal'))).value, isFalse);
    expect(find.textContaining('pets and street dogs'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('label-vehicle')));
    expect(client.prefs.labels['vehicle'], isFalse);
  });

  testWidgets('notifications: Person shows when the hub can tell people apart', (tester) async {
    await openSettings(tester, person: true);
    await tapAndSettle(tester, find.byKey(const Key('settings-notifications')));
    await settleUntil(tester, find.byKey(const Key('type-person')));
  });

  testWidgets('camera alerts: reason line follows the settings; a failed save is undone and explained', (tester) async {
    final client = await openSettings(tester);
    await tapAndSettle(tester, find.byKey(const Key('settings-camera-$camId')));
    await settleUntil(tester, find.byKey(const Key('cam-alerts')));
    await tapAndSettle(tester, find.byKey(const Key('cam-alerts')));
    await settleUntil(tester, find.text('This camera alerts right now.'));

    await tapAndSettle(tester, find.byKey(const Key('alerts-enabled')));
    expect(client.alertsValue.enabled, isFalse);
    expect(find.text('Alerts from this camera are off.'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('alerts-enabled')));

    await tapAndSettle(tester, find.text('High'));
    expect(client.alertsValue.sensitivity, 'high');

    client.failAlerts = true;
    await tapAndSettle(tester, find.byKey(const Key('alerts-enabled')));
    expect(switchValue(tester, 'alerts-enabled'), isTrue); // put back
    expect(find.text('That change was not saved. Check your connection and try again.'), findsWidgets);
  });

  testWidgets('activity zones: add, drag a corner, ignore an area, save; leaving asks first', (tester) async {
    final client = await openSettings(tester);
    await tapAndSettle(tester, find.byKey(const Key('settings-camera-$camId')));
    await settleUntil(tester, find.byKey(const Key('cam-alerts')));
    await tapAndSettle(tester, find.byKey(const Key('cam-alerts')));
    await settleUntil(tester, find.byKey(const Key('zones')));
    expect(find.text('Whole picture'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('zones')));
    await settleUntil(tester, find.byKey(const Key('zone-add')));
    expect(find.textContaining('No picture from the camera'), findsOneWidget); // camera offline in this fake
    expect(find.textContaining('Movement anywhere in the picture'), findsOneWidget);

    // A gate zone: drag its first corner to the top-left.
    await tapAndSettle(tester, find.byKey(const Key('zone-add')));
    expect(find.textContaining('Only movement inside the green areas'), findsOneWidget);
    await tester.drag(find.byKey(const Key('corner-0')), const Offset(-60, -40));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('zone-add-corner')));
    expect(find.byKey(const Key('corner-4')), findsOneWidget);

    // A second zone, set to ignore.
    await tapAndSettle(tester, find.byKey(const Key('zone-add')));
    await tapAndSettle(tester, find.descendant(of: find.byKey(const Key('zone-kind-z2')), matching: find.text('Ignore here')));

    // Leaving asks first; keep editing, then save.
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester);
    expect(find.text('Leave without saving the zones?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Keep editing'));
    await tapAndSettle(tester, find.byKey(const Key('zones-save')));
    final zones = client.alertsValue.zones;
    expect(zones.map((z) => z.kind), ['alert', 'ignore']);
    expect(zones.first.points, hasLength(5));
    expect(zones.first.points.first[0], lessThan(0.3), reason: 'the dragged corner moved left');
    await settleUntil(tester, find.text('2 zones'));
  });

  testWidgets('schedule: presets save; custom ranges are checked before saving', (tester) async {
    final client = await openSettings(tester);
    await tapAndSettle(tester, find.byKey(const Key('settings-camera-$camId')));
    await settleUntil(tester, find.byKey(const Key('cam-alerts')));
    await tapAndSettle(tester, find.byKey(const Key('cam-alerts')));
    await settleUntil(tester, find.byKey(const Key('schedule')));
    expect(find.text('All the time'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('schedule')));
    await tapAndSettle(tester, find.byKey(const Key('preset-night')));
    await tapAndSettle(tester, find.byKey(const Key('schedule-save')));
    expect(client.alertsValue.schedule.enabled, isTrue);
    expect(client.alertsValue.schedule.windows.single.start, '22:00');
    await settleUntil(tester, find.text('Every night, 10 pm to 6 am'));

    await tapAndSettle(tester, find.byKey(const Key('schedule')));
    await tapAndSettle(tester, find.byKey(const Key('preset-custom')));
    // Untick every day: the range is explained and Save is off.
    for (final d in ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun']) {
      await tapAndSettle(tester, find.byKey(Key('day-$d')).first);
    }
    expect(find.text('Choose at least one day.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('schedule-save'))).onPressed, isNull);
    await tapAndSettle(tester, find.byKey(const Key('day-sat')).first);
    await tapAndSettle(tester, find.byKey(const Key('add-range')));
    expect(find.byKey(const Key('window-1')), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('schedule-save')));
    expect(client.alertsValue.schedule.windows.length, 2);
    expect(client.alertsValue.schedule.windows.first.days, ['sat']);
    await settleUntil(tester, find.text('2 time ranges'));
  });

  testWidgets('a viewer sees settings but can only snooze', (tester) async {
    final client = await openSettings(tester, role: 'viewer');
    await tapAndSettle(tester, find.byKey(const Key('settings-camera-$camId')));
    await settleUntil(tester, find.byKey(const Key('cam-alerts')));
    await tapAndSettle(tester, find.byKey(const Key('cam-alerts')));
    await settleUntil(tester, find.byKey(const Key('alerts-enabled')));
    expect(find.textContaining('Only the owner or an admin'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byKey(const Key('alerts-enabled'))).onChanged, isNull);
    await tapAndSettle(tester, find.byKey(const Key('snooze')));
    await tapAndSettle(tester, find.byKey(const Key('snooze-30')));
    expect(client.snoozed, [30]);
    await settleUntil(tester, find.textContaining('You snoozed this camera until'));
  });

  testWidgets('modes: choose cameras per mode; the current mode is marked', (tester) async {
    final client = await openSettings(tester);
    await tapAndSettle(tester, find.byKey(const Key('settings-modes')));
    await settleUntil(tester, find.byKey(const Key('mode-away-$camId')));
    expect(find.text('Now'), findsOneWidget);
    expect(switchValue(tester, 'mode-home-$camId'), isFalse);
    expect(switchValue(tester, 'mode-away-$camId'), isTrue);
    await tapAndSettle(tester, find.byKey(const Key('mode-away-$camId')));
    expect(client.modeWrites.single.$1, 'away');
    expect(client.modeWrites.single.$2, isEmpty);
    expect(switchValue(tester, 'mode-away-$camId'), isFalse);
  });

  testWidgets('sign out asks first, then returns to the welcome screen', (tester) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('sign-out')), 200, scrollable: find.byType(Scrollable).last);
    await tapAndSettle(tester, find.byKey(const Key('sign-out')));
    expect(find.text('Sign out of Sconce?'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm-sign-out')));
    await settleUntil(tester, find.text('Keep an eye on home'));
  });
}
