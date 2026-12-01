import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../data/errors.dart';
import '../../data/hub/clip_gateway.dart';
import '../../data/hub/hub_client.dart';
import '../../data/models/models.dart';
import '../live/live_controller.dart' show tempDirProvider;

/// What the timeline shows. Groups match the customer's words, not the event types.
enum TypeGroup { all, motion, person, vehicle, animal, camera, hub, manual }

/// Groups found by what the hub recognised rather than by type (Phase 3 labels).
const typeGroupLabels = <TypeGroup, List<String>>{
  TypeGroup.vehicle: ['vehicle'],
  TypeGroup.animal: ['animal'],
};

const typeGroupTypes = <TypeGroup, List<String>>{
  TypeGroup.motion: ['motion'],
  TypeGroup.person: ['person'],
  TypeGroup.camera: ['tamper', 'camera_offline', 'camera_battery_low'],
  TypeGroup.hub: ['hub_on_battery', 'hub_internet_lost', 'storage_low'],
  TypeGroup.manual: ['manual'],
};

enum DayRange { any, today, yesterday, week, day }

class EventFilter {
  const EventFilter({this.cameraId, this.group = TypeGroup.all, this.range = DayRange.any, this.day, this.importantOnly = false});
  final String? cameraId;
  final TypeGroup group;
  final DayRange range;

  /// The chosen date when [range] is [DayRange.day].
  final DateTime? day;
  final bool importantOnly;

  bool get isDefault => cameraId == null && group == TypeGroup.all && range == DayRange.any && !importantOnly;

  EventFilter copy({String? cameraId, bool clearCamera = false, TypeGroup? group, DayRange? range, DateTime? day, bool? importantOnly}) => EventFilter(
        cameraId: clearCamera ? null : (cameraId ?? this.cameraId),
        group: group ?? this.group,
        range: range ?? this.range,
        day: day ?? this.day,
        importantOnly: importantOnly ?? this.importantOnly,
      );

  /// `(from, to)` in phone local time; to is exclusive.
  (DateTime?, DateTime?) window(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (range) {
      DayRange.any => (null, null),
      DayRange.today => (today, null),
      DayRange.yesterday => (today.subtract(const Duration(days: 1)), today),
      DayRange.week => (today.subtract(const Duration(days: 6)), null),
      DayRange.day => day == null ? (null, null) : (DateTime(day!.year, day!.month, day!.day), DateTime(day!.year, day!.month, day!.day + 1)),
    };
  }

  /// Whether an event that just arrived belongs in the current list.
  bool matches(HubEvent e, DateTime now) {
    if (cameraId != null && e.cameraId != cameraId) return false;
    final types = typeGroupTypes[group];
    if (types != null && !types.contains(e.type)) return false;
    if (importantOnly && !e.important) return false;
    final (from, to) = window(now);
    final t = e.startedAt.toLocal();
    if (from != null && t.isBefore(from)) return false;
    if (to != null && !t.isBefore(to)) return false;
    return true;
  }
}

class EventsState {
  const EventsState({
    required this.items,
    required this.next,
    required this.filter,
    required this.role,
    required this.cameras,
    this.loadingMore = false,
    this.moreError,
    this.reloading = false,
    this.personDetection = false,
    this.labels = const [],
  });
  final List<HubEvent> items;
  final String? next;
  final EventFilter filter;
  final String role;

  /// Camera ID → name, including cameras that still exist only for filtering.
  final Map<String, String> cameras;
  final bool loadingMore;
  final Object? moreError;

  /// True while a new filter is loading; the old list stays visible meanwhile.
  final bool reloading;

  /// The hub can tell people from other movement (contract `features.person`).
  final bool personDetection;

  /// What the hub can recognise (Phase 3).
  final List<String> labels;

  bool get hasMore => next != null;
  bool get canEdit => role == 'owner' || role == 'admin';

  EventsState copy({
    List<HubEvent>? items,
    String? next,
    bool clearNext = false,
    EventFilter? filter,
    Map<String, String>? cameras,
    bool? loadingMore,
    Object? moreError,
    bool clearMoreError = false,
    bool? reloading,
  }) =>
      EventsState(
        items: items ?? this.items,
        next: clearNext ? null : (next ?? this.next),
        filter: filter ?? this.filter,
        role: role,
        cameras: cameras ?? this.cameras,
        loadingMore: loadingMore ?? this.loadingMore,
        moreError: clearMoreError ? null : (moreError ?? this.moreError),
        reloading: reloading ?? this.reloading,
        personDetection: personDetection,
        labels: labels,
      );
}

class EventsController extends AsyncNotifier<EventsState> {
  EventsController(this.hubId);
  final String hubId;
  EventFilter _filter = const EventFilter();
  late HubClient _client;
  static const pageSize = 30;

  @override
  Future<EventsState> build() async {
    _client = await ref.watch(hubClientProvider(hubId).future);
    final hubs = await ref.watch(myHubsProvider.future);
    final role = hubs.where((h) => h.hubId == hubId).firstOrNull?.role ?? 'viewer';
    final rt = await ref.watch(hubRealtimeProvider(hubId).future);
    final sub = rt.messages.listen(_apply);
    ref.onDispose(sub.cancel);
    final (cams, hub, page) = await (_client.cameras(), _client.hub(), _load(_filter, null)).wait;
    final cameras = {for (final c in cams) c.id: c.name};
    _labels = hub.features.labels;
    return EventsState(items: page.items, next: page.next, filter: _filter, role: role, cameras: cameras, personDetection: hub.features.person, labels: _labels);
  }

  List<String> _labels = const [];

  Future<({List<HubEvent> items, String? next})> _load(EventFilter f, String? cursor) {
    final (from, to) = f.window(clock.now());
    return _client.events(
      cameraIds: f.cameraId == null ? null : [f.cameraId!],
      // Hubs that recognise people put them on motion events too: find them by label.
      types: f.group == TypeGroup.person && _labels.contains('person') ? null : typeGroupTypes[f.group],
      labels: f.group == TypeGroup.person && _labels.contains('person') ? const ['person'] : typeGroupLabels[f.group],
      from: from,
      to: to,
      importantOnly: f.importantOnly,
      cursor: cursor,
      limit: pageSize,
    );
  }

  void _apply(HubMessage m) {
    final cur = state.value;
    if (cur == null) return;
    switch (m.type) {
      case 'resync':
        ref.invalidateSelf();
      case 'event.created':
        final e = HubEvent.fromJson(m.data['event'] as Map<String, dynamic>);
        if (cur.filter.matches(e, clock.now()) && !cur.items.any((x) => x.id == e.id)) {
          state = AsyncData(cur.copy(items: [e, ...cur.items]));
        }
      case 'event.updated':
        final e = HubEvent.fromJson(m.data['event'] as Map<String, dynamic>);
        state = AsyncData(cur.copy(items: [for (final x in cur.items) x.id == e.id ? e : x]));
      case 'event.deleted':
        state = AsyncData(cur.copy(items: cur.items.where((x) => x.id != m.data['id']).toList()));
      case 'camera.updated':
        final c = Camera.fromJson(m.data['camera'] as Map<String, dynamic>);
        state = AsyncData(cur.copy(cameras: {...cur.cameras, c.id: c.name}));
    }
  }

  Future<void> setFilter(EventFilter f) async {
    _filter = f;
    final cur = state.value;
    if (cur == null) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData(cur.copy(filter: f, reloading: true));
    try {
      final page = await _load(f, null);
      if (!identical(f, _filter)) return; // a newer filter is loading
      state = AsyncData((state.value ?? cur).copy(items: page.items, next: page.next, clearNext: page.next == null, filter: f, clearMoreError: true, reloading: false));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  /// Next page, when the list is scrolled near its end.
  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.loadingMore) return;
    state = AsyncData(cur.copy(loadingMore: true, clearMoreError: true));
    try {
      final page = await _load(cur.filter, cur.next);
      final now = state.value ?? cur;
      final seen = now.items.map((e) => e.id).toSet();
      state = AsyncData(now.copy(items: [...now.items, ...page.items.where((e) => !seen.contains(e.id))], next: page.next, clearNext: page.next == null, loadingMore: false));
    } catch (e) {
      state = AsyncData((state.value ?? cur).copy(loadingMore: false, moreError: e));
    }
  }

  /// Marks or unmarks an event as important. Throws IMPORTANT_LIMIT when the card's share is used.
  Future<void> setImportant(String id, bool important) async {
    final cur = state.value;
    if (cur == null) return;
    HubEvent swap(HubEvent e) => e.id == id ? e.copyWith(important: important) : e;
    state = AsyncData(cur.copy(items: cur.items.map(swap).toList()));
    try {
      await _client.markImportant(id, important);
    } catch (_) {
      final now = state.value;
      if (now != null) state = AsyncData(now.copy(items: [for (final e in now.items) e.id == id ? e.copyWith(important: !important) : e]));
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    await _client.deleteEvent(id);
    final cur = state.value;
    if (cur != null) state = AsyncData(cur.copy(items: cur.items.where((e) => e.id != id).toList()));
  }
}

final eventsProvider = AsyncNotifierProvider.autoDispose.family<EventsController, EventsState, String>(EventsController.new);

/// One event, for the detail screen (also opened from a notification).
final eventProvider = FutureProvider.autoDispose.family<HubEvent, (String, String)>((ref, key) async {
  final client = await ref.watch(hubClientProvider(key.$1).future);
  return client.event(key.$2);
});

final storageProvider = FutureProvider.autoDispose.family<Storage, String>((ref, hubId) async {
  final client = await ref.watch(hubClientProvider(hubId).future);
  return client.storage();
});

/// Recently shown thumbnails, so scrolling back does not fetch them again.
class ThumbCache {
  final _map = <String, Uint8List>{}; // insertion-ordered: oldest first
  static const max = 200;
  Uint8List? get(String id) {
    final v = _map.remove(id);
    if (v != null) _map[id] = v;
    return v;
  }

  void put(String id, Uint8List v) {
    _map[id] = v;
    while (_map.length > max) {
      _map.remove(_map.keys.first);
    }
  }
}

final thumbCacheProvider = Provider.family<ThumbCache, String>((ref, hubId) => ThumbCache());

final thumbnailProvider = FutureProvider.autoDispose.family<Uint8List, (String, String)>((ref, key) async {
  final cache = ref.watch(thumbCacheProvider(key.$1));
  final hit = cache.get(key.$2);
  if (hit != null) return hit;
  final client = await ref.watch(hubClientProvider(key.$1).future);
  final b = Uint8List.fromList(await client.eventThumbnail(key.$2));
  cache.put(key.$2, b);
  return b;
});

/// The loopback gateway the video player streams clips through, while a clip screen is open.
final clipGatewayProvider = FutureProvider.autoDispose.family<ClipGateway, String>((ref, hubId) async {
  final client = await ref.watch(hubClientProvider(hubId).future);
  final g = await ClipGateway.start(client);
  ref.onDispose(g.close);
  return g;
});

/// Downloads a clip to a temporary file. The caller deletes it.
Future<File> downloadClip(HubClient client, String eventId, Directory dir) async {
  final res = await client.send('GET', '/events/$eventId/clip.mp4');
  if (res.statusCode != 200) {
    await res.drain<void>();
    throw ApiError.fromResponse(res.statusCode, '');
  }
  final f = File('${dir.path}/sconce-$eventId.mp4');
  await res.pipe(f.openWrite());
  return f;
}

/// Opens the phone's share sheet for a file.
typedef FileSharer = Future<void> Function(String path, String text);
final fileSharerProvider = Provider<FileSharer>((ref) => (path, text) async {
      await SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'video/mp4')], text: text));
    });

/// Temp directory helper re-exported for the events screens.
final eventsTempDirProvider = Provider((ref) => ref.watch(tempDirProvider));
