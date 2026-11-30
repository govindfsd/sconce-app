import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/hub/hub_client.dart';
import '../../data/hub/hub_connection.dart';
import '../../data/hub/realtime.dart';
import '../../data/models/models.dart';

/// Everything the home screen shows for one hub.
class HomeState {
  const HomeState({required this.hub, required this.cameras, required this.role, required this.path, this.live = true});
  final Hub hub;
  final List<Camera> cameras;
  final String role;
  final HubPath? path;

  /// False while the real-time channel is reconnecting (data may be stale).
  final bool live;

  bool get canChangeMode => role == 'owner' || role == 'admin';

  HomeState copyWith({Hub? hub, List<Camera>? cameras, HubPath? path, bool? live}) =>
      HomeState(hub: hub ?? this.hub, cameras: cameras ?? this.cameras, role: role, path: path ?? this.path, live: live ?? this.live);
}

/// Loads the hub and cameras, then keeps them current from the real-time channel.
class HomeController extends AsyncNotifier<HomeState> {
  HomeController(this.hubId);
  final String hubId;

  HubClient? _client;

  @override
  Future<HomeState> build() async {
    final client = await ref.watch(hubClientProvider(hubId).future);
    _client = client;
    final hubs = await ref.watch(myHubsProvider.future);
    final role = hubs.firstWhere((h) => h.hubId == hubId, orElse: () => MyHub(hubId: hubId, role: 'viewer')).role;

    final rt = HubRealtime(client);
    final subs = [
      rt.messages.listen(_apply),
      rt.states.listen((s) {
        final cur = state.value;
        if (cur != null) state = AsyncData(cur.copyWith(live: s == RealtimeState.connected));
        if (s == RealtimeState.signedOut) ref.invalidate(myHubsProvider);
      }),
    ];
    ref.onDispose(() async {
      for (final s in subs) {
        await s.cancel();
      }
      await rt.dispose();
    });
    rt.start();

    final results = await Future.wait([client.hub(), client.cameras()]);
    return HomeState(hub: results[0] as Hub, cameras: results[1] as List<Camera>, role: role, path: client.path);
  }

  void _apply(HubMessage m) {
    final cur = state.value;
    if (cur == null) return;
    switch (m.type) {
      case 'resync':
        ref.invalidateSelf();
      case 'camera.updated':
        final cam = Camera.fromJson(m.data['camera'] as Map<String, dynamic>);
        final list = [...cur.cameras];
        final i = list.indexWhere((c) => c.id == cam.id);
        if (i < 0) {
          list.add(cam);
        } else {
          list[i] = cam;
        }
        state = AsyncData(cur.copyWith(cameras: list));
      case 'camera.removed':
        state = AsyncData(cur.copyWith(cameras: cur.cameras.where((c) => c.id != m.data['id']).toList()));
      case 'hub.updated':
        final h = m.data['hub'];
        if (h is Map<String, dynamic>) state = AsyncData(cur.copyWith(hub: Hub.fromJson(h)));
      case 'mode.changed':
        state = AsyncData(cur.copyWith(hub: cur.hub.copyWith(mode: m.data['mode'] as String)));
    }
  }

  /// Changes Home/Away/Night. Shows the new mode at once; puts it back if the hub refuses.
  Future<void> setMode(String mode) async {
    final cur = state.value;
    final client = _client;
    if (cur == null || client == null || cur.hub.mode == mode) return;
    state = AsyncData(cur.copyWith(hub: cur.hub.copyWith(mode: mode)));
    try {
      await client.setMode(mode);
      // The hub re-sends cameras with their new armed state.
    } catch (e) {
      final now = state.value;
      if (now != null) state = AsyncData(now.copyWith(hub: now.hub.copyWith(mode: cur.hub.mode)));
      rethrow;
    }
  }
}

final homeProvider = AsyncNotifierProvider.family<HomeController, HomeState, String>(HomeController.new);

/// The latest snapshot of a camera. Refetched when the camera's lastSnapshotAt changes.
final snapshotProvider = FutureProvider.autoDispose.family<Uint8List, (String, String, DateTime?)>((ref, key) async {
  final (hubId, cameraId, _) = key;
  final client = await ref.watch(hubClientProvider(hubId).future);
  return Uint8List.fromList(await client.snapshot(cameraId, maxWidth: 640));
});
