// Widget tests for the events timeline, filters, event screen and storage, with an in-memory hub.
import 'dart:async';
import 'dart:io';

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
import 'package:sconce/features/events/event_detail_screen.dart';

import 'app_test_helpers.dart';

const hubId = 'HUB-1', camId = 'CAM-1';
final jpeg = File('../mock_hub/internal/assets/media/frames/001.jpg').readAsBytesSync();

class MemoryHub extends HubClient {
  MemoryHub(RelayApi relay, this.stored)
      : super(
          hubId: hubId,
          pin: 'x',
          connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})),
          tokens: HubTokens(relay, sid: 's'),
        );
  final List<HubEvent> stored; // newest first
  final deleted = <String>[];
  final queries = <List<String>?>[];

  @override
  HubPath? get path => HubPath.local;
  @override
  Future<Hub> hub() async => const Hub(id: hubId, name: 'Home', mode: 'away');
  @override
  Future<List<Camera>> cameras() async => const [Camera(id: camId, name: 'Front door', online: true, armed: true)];
  @override
  Future<List<int>> snapshot(String id, {int maxWidth = 640}) async => jpeg;
  @override
  Future<List<int>> eventThumbnail(String id) async => jpeg;
  @override
  Future<HubEvent> event(String id) async => stored.firstWhere((e) => e.id == id, orElse: () => throw ApiError('NOT_FOUND', status: 404));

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
  }) async {
    queries.add(types);
    final list = stored.where((e) => (types == null || types.contains(e.type)) && (!importantOnly || e.important)).toList();
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + limit).clamp(0, list.length);
    return (items: list.sublist(start, end), next: end < list.length ? '$end' : null);
  }

  @override
  Future<HubEvent> markImportant(String id, bool important) async {
    final i = stored.indexWhere((e) => e.id == id);
    return stored[i] = stored[i].copyWith(important: important);
  }

  @override
  Future<void> deleteEvent(String id) async {
    deleted.add(id);
    stored.removeWhere((e) => e.id == id);
  }

  @override
  Future<Storage> storage() async => Storage(
        totalBytes: 125000000000,
        usedBytes: 41000000000,
        importantLimitBytes: 25000000000,
        importantBytes: 900000000,
        retention: Retention(estimatedDays: 23, oldestClipAt: DateTime(2026, 11, 6)),
      );
}

/// Real-time channel driven by the test.
class FakeRealtime extends HubRealtime {
  FakeRealtime(super.client);
  final ctrl = StreamController<HubMessage>.broadcast();
  @override
  Stream<HubMessage> get messages => ctrl.stream;
  @override
  void start() {}
  @override
  Future<void> dispose() async {}
}

HubEvent ev(String id, String type, DateTime at, {String? cam = camId, bool important = false, bool clip = true}) => HubEvent(
      id: id,
      type: type,
      cameraId: cam,
      startedAt: at,
      important: important,
      thumbnail: cam != null,
      alerted: true,
      modeAtEvent: 'away',
      clip: Clip(available: clip, durationS: 14, sizeBytes: 1000),
    );

Future<(MemoryHub, FakeRealtime)> openEvents(WidgetTester tester, List<HubEvent> events, {String role = 'owner'}) async {
  phoneSize(tester);
  late MemoryHub client;
  late FakeRealtime rt;
  final overrides = <Override>[
    hubClientProvider.overrideWith((ref, id) async => client = MemoryHub(ref.watch(relayApiProvider), events)),
    hubRealtimeProvider.overrideWith((ref, id) async => rt = FakeRealtime(await ref.watch(hubClientProvider(id).future))),
    clipPlayerBuilderProvider.overrideWithValue((context, url) => Text('player ${url.path.split('/').last}')),
  ];
  final auth = await pumpApp(tester, hubs: [MyHub(hubId: hubId, name: 'Home', role: role)], overrides: overrides);
  await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
  await settleUntil(tester, find.text('Front door'));
  await tester.tap(find.text('Events'));
  await settleUntil(tester, find.byKey(const Key('filter-kind')));
  return (client, rt);
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 9, 4);
  final yesterday = today.subtract(const Duration(days: 1));

  List<HubEvent> sample() => [
        ev('e3', 'motion', today, important: true),
        ev('e2', 'hub_on_battery', today.subtract(const Duration(minutes: 30)), cam: null, clip: false),
        ev('e1', 'motion', yesterday),
      ];

  testWidgets('timeline: grouped by day, plain words, important marked', (tester) async {
    await openEvents(tester, sample());
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Hub'), findsOneWidget);
    expect(find.textContaining('Hub on backup power'), findsOneWidget);
    expect(find.textContaining('Movement'), findsNWidgets(2));
    expect(find.textContaining('14 s'), findsNWidgets(2));
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  testWidgets('filter by kind, and a clear way out when nothing matches', (tester) async {
    final (client, _) = await openEvents(tester, sample());
    await tester.tap(find.byKey(const Key('filter-kind')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('option-Hub alerts')));
    await settle(tester);
    expect(client.queries.last, ['hub_on_battery', 'hub_internet_lost', 'storage_low']);
    expect(find.textContaining('Hub on backup power'), findsOneWidget);
    expect(find.textContaining('Movement'), findsNothing);

    await tester.tap(find.byKey(const Key('filter-kind')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('option-Your recordings')));
    await settle(tester);
    expect(find.text('No events match these filters'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await settle(tester);
    expect(find.textContaining('Movement'), findsNWidgets(2));
  });

  testWidgets('a new event appears at the top while watching', (tester) async {
    final (_, rt) = await openEvents(tester, sample());
    rt.ctrl.add(HubMessage(type: 'event.created', data: {'event': ev('e4', 'tamper', DateTime.now()).toJson()}));
    await settle(tester);
    expect(find.textContaining('Camera moved or covered'), findsOneWidget);
  });

  testWidgets('no events yet', (tester) async {
    await openEvents(tester, []);
    expect(find.text('Nothing has happened yet'), findsOneWidget);
  });

  testWidgets('event screen: clip plays, details shown, owner can delete', (tester) async {
    final (client, _) = await openEvents(tester, sample());
    await tester.tap(find.textContaining('Movement').first);
    await settleUntil(tester, find.text('player e3'));
    expect(find.text('Away'), findsOneWidget); // mode at the time
    expect(find.byKey(const Key('download')), findsOneWidget);
    expect(find.byKey(const Key('share')), findsOneWidget);
    expect(find.text('Not important'), findsOneWidget); // already important
    expect(find.byKey(const Key('watch-live')), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete')));
    await settle(tester);
    expect(find.text('Delete this event?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete')));
    await settleUntil(tester, find.byKey(const Key('filter-kind')));
    expect(client.deleted, ['e3']);
  });

  testWidgets('event screen as a viewer: watch and share, no delete or important', (tester) async {
    await openEvents(tester, sample(), role: 'viewer');
    await tester.tap(find.textContaining('Movement').first);
    await settleUntil(tester, find.text('player e3'));
    expect(find.byKey(const Key('share')), findsOneWidget);
    expect(find.byKey(const Key('delete')), findsNothing);
    expect(find.byKey(const Key('important')), findsNothing);
  });

  testWidgets('storage: days that fit and how cleanup works', (tester) async {
    await openEvents(tester, sample());
    await tester.tap(find.byKey(const Key('storage')));
    await settleUntil(tester, find.text('About 23 days of recordings fit'));
    expect(find.textContaining('the oldest clips are removed'), findsOneWidget);
    expect(find.text('41 of 125 GB'), findsOneWidget);
    expect(find.text('Working normally'), findsOneWidget);
  });
}
