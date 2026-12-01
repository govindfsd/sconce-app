// Live view logic, free of widgets: picks the source for the path, keeps the session alive,
// notices stalls and reconnects, chooses quality by network, counts data, saves snapshots
// and clips to the phone.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/providers.dart';
import '../../data/errors.dart';
import '../../data/hub/hub_client.dart';
import '../../data/hub/hub_connection.dart';
import '../../data/models/models.dart' show LiveSession;
import '../home/home_controller.dart';
import '../onboarding/onboarding_providers.dart' show permissionGateProvider;
import '../onboarding/setup_platform.dart' show AppPermission, PermissionResult;
import 'live_sources.dart';
import 'webrtc_source.dart';
import '../../core/util/streams.dart';

enum NetworkKind { wifi, mobile, other, none }

/// The phone's current network. Mobile data means: start at low quality and show data use.
final networkKindProvider = StreamProvider<NetworkKind>((ref) async* {
  NetworkKind map(List<ConnectivityResult> r) => r.contains(ConnectivityResult.wifi) || r.contains(ConnectivityResult.ethernet)
      ? NetworkKind.wifi
      : r.contains(ConnectivityResult.mobile)
          ? NetworkKind.mobile
          : r.contains(ConnectivityResult.none)
              ? NetworkKind.none
              : NetworkKind.other;
  final c = Connectivity();
  yield map(await c.checkConnectivity());
  yield* c.onConnectivityChanged.map(map);
});

typedef LiveSourceFactory = LiveSource Function(HubClient client, String cameraId, {required bool remote, required bool fallback, bool audio});

final liveSourceFactoryProvider = Provider<LiveSourceFactory>((ref) {
  final relay = ref.watch(relayApiProvider);
  return (client, cameraId, {required remote, required fallback, audio = false}) {
    if (fallback) return SnapshotSource(client, cameraId);
    // Sound needs WebRTC, also at home (MJPEG has no audio).
    if (audio) return WebRtcSource(client, relay, cameraId, audio: true);
    return remote ? WebRtcSource(client, relay, cameraId) : MjpegSource(client, cameraId);
  };
});

/// The person said no to the microphone (Talk explains how to allow it in Settings).
class MicDenied implements Exception {
  const MicDenied();
}

/// Saves to the phone's photo library (album "Sconce").
abstract class MediaSaver {
  Future<void> saveImage(Uint8List jpeg, String name);
  Future<void> saveVideo(String path);
}

class SaveDenied implements Exception {
  const SaveDenied();
}

class GalleryMediaSaver implements MediaSaver {
  Future<void> _access() async {
    if (!await Gal.hasPermission(toAlbum: true) && !await Gal.requestPermission(toAlbum: true)) throw const SaveDenied();
  }

  @override
  Future<void> saveImage(Uint8List jpeg, String name) async {
    await _access();
    await Gal.putImageBytes(jpeg, album: 'Sconce', name: name);
  }

  @override
  Future<void> saveVideo(String path) async {
    await _access();
    await Gal.putVideo(path, album: 'Sconce');
  }
}

final mediaSaverProvider = Provider<MediaSaver>((ref) => GalleryMediaSaver());
final tempDirProvider = Provider<Future<Directory> Function()>((ref) => getTemporaryDirectory);

class LiveTimings {
  const LiveTimings({
    this.stallAfter = const Duration(seconds: 4),
    this.restartAfter = const Duration(seconds: 12),
    this.webrtcGiveUpAfter = const Duration(seconds: 10),
    this.tick = const Duration(seconds: 1),
    this.meterEvery = const Duration(seconds: 5),
    this.clipPollEvery = const Duration(seconds: 1),
  });
  final Duration stallAfter, restartAfter, webrtcGiveUpAfter, tick, meterEvery, clipPollEvery;
}

final liveTimingsProvider = Provider<LiveTimings>((ref) => const LiveTimings());

enum LiveStatus { connecting, playing, stalled, paused, error }

/// Target bit rates (contract 7.6); MB a minute = kbps × 60 / 8000.
const qualityKbps = {'low': 300, 'medium': 600, 'high': 1200};
double mbPerMinute(int kbps) => kbps * 60 / 8000;

class LiveViewState {
  const LiveViewState({
    this.status = LiveStatus.connecting,
    this.picture,
    this.quality = 'low',
    this.transport,
    this.path,
    this.network = NetworkKind.wifi,
    this.estKbps = 0,
    this.measuredKbps,
    this.bytesUsed = 0,
    this.nightVision = false,
    this.error,
    this.recording = false,
    this.sound = false,
    this.talking = false,
  });

  final LiveStatus status;
  final LivePicture? picture;
  final String quality;
  final String? transport;
  final HubPath? path;
  final NetworkKind network;
  final int estKbps;
  final int? measuredKbps;
  final int bytesUsed;
  final bool nightVision;
  final Object? error;
  final bool recording;

  /// Sound is on (WebRTC with audio); [talking] while the person holds Talk.
  final bool sound;
  final bool talking;

  bool get onMobileData => network == NetworkKind.mobile;

  /// True when only pictures every few seconds are possible.
  bool get isSnapshots => transport == 'snapshots';

  LiveViewState copy({
    LiveStatus? status,
    LivePicture? picture,
    String? quality,
    String? transport,
    HubPath? path,
    NetworkKind? network,
    int? estKbps,
    int? measuredKbps,
    int? bytesUsed,
    bool? nightVision,
    Object? error,
    bool clearError = false,
    bool? recording,
    bool? sound,
    bool? talking,
  }) =>
      LiveViewState(
        status: status ?? this.status,
        picture: picture ?? this.picture,
        quality: quality ?? this.quality,
        transport: transport ?? this.transport,
        path: path ?? this.path,
        network: network ?? this.network,
        estKbps: estKbps ?? this.estKbps,
        measuredKbps: measuredKbps ?? this.measuredKbps,
        bytesUsed: bytesUsed ?? this.bytesUsed,
        nightVision: nightVision ?? this.nightVision,
        error: clearError ? null : (error ?? this.error),
        recording: recording ?? this.recording,
        sound: sound ?? this.sound,
        talking: talking ?? this.talking,
      );
}

class LiveController extends Notifier<LiveViewState> {
  LiveController(this.key);
  final (String, String) key;
  String get hubId => key.$1;
  String get cameraId => key.$2;

  HubClient? _client;
  LiveSource? _source;
  StreamSubscription<LivePicture>? _sub;
  Timer? _heartbeat, _watchdog, _meter;
  DateTime? _lastPicture;
  DateTime _startedAt = DateTime.fromMillisecondsSinceEpoch(0);
  int _restarts = 0;
  int _bytesBefore = 0;
  int _lastBytes = 0;
  bool _fallback = false;
  bool _active = false;
  int _generation = 0;

  set _s(LiveViewState v) {
    if (ref.mounted) state = v;
  }

  @override
  LiveViewState build() {
    ref.onDispose(() => unawaited(_stopSource().catchError((Object _) {})));
    ref.listen(networkKindProvider, (_, next) {
      final n = next.value;
      if (n != null) unawaited(_networkChanged(n));
    });
    // The screen calls start() once it is shown.
    return const LiveViewState();
  }

  LiveTimings get _t => ref.read(liveTimingsProvider);

  Future<HubClient> _getClient() async {
    final HubClient c = _client ?? await ref.read(hubClientProvider(hubId).future);
    _client = c;
    return c;
  }

  /// Starts (or restarts) the stream.
  Future<void> _starts = Future.value();

  /// Starts (or restarts) the stream. Starts run one after another: each first closes the
  /// previous session on the hub, so this phone never holds more than one of its two live views.
  /// A start that a newer one replaced before its turn does nothing.
  Future<void> start() {
    final gen = ++_generation;
    final run = _starts.then((_) => _start(gen));
    _starts = run.catchError((Object _) {});
    return run;
  }

  Future<void> _start(int gen) async {
    if (!ref.mounted || gen != _generation) return;
    await _stopSource();
    if (!ref.mounted || gen != _generation) return;
    _active = true;
    _s = state.copy(status: LiveStatus.connecting, clearError: true);
    try {
      final client = await _getClient();
      await client.endpoint();
      final remote = client.path == HubPath.remote;
      final net = await _network();
      final quality = await _preferredQuality(net, remote);
      final source = ref.read(liveSourceFactoryProvider)(client, cameraId, remote: remote, fallback: _fallback, audio: _audio && !_fallback);
      _source = source;
      _sub = source.pictures.listen(_onPicture, onError: (Object e) => _onSourceError(e, gen));
      _startedAt = clock.now();
      _lastPicture = null;
      final session = await source.start(quality);
      if (!ref.mounted || gen != _generation) {
        await source.stop();
        return;
      }
      _session = session;
      _s = state.copy(
        sound: _audio && source.transport == 'webrtc',
        talking: false,
        transport: source.transport,
        path: client.path,
        network: net,
        quality: quality,
        estKbps: session?.estKbps ?? (source.transport == 'snapshots' ? 80 : qualityKbps[quality]),
        nightVision: session?.nightVision ?? state.nightVision,
      );
      if (session != null) {
        _heartbeat = Timer.periodic(Duration(seconds: session.heartbeatIntervalS), (_) => _beat(session.sessionId, gen));
      }
      _watchdog = Timer.periodic(_t.tick, (_) => _check(gen));
      _meter = Timer.periodic(_t.meterEvery, (_) => _measure());
    } on ApiError catch (e) {
      if (!ref.mounted || gen != _generation) return;
      await _stopSource();
      _s = state.copy(status: LiveStatus.error, error: e);
    } catch (e) {
      // A WebRTC set-up failure: fall back to pictures every few seconds.
      if (!ref.mounted || gen != _generation) return;
      if (!_fallback) {
        _fallback = true;
        unawaited(start());
      } else {
        await _stopSource();
        _s = state.copy(status: LiveStatus.error, error: e);
      }
    }
  }

  /// The network type, waiting briefly for the first reading at start-up.
  Future<NetworkKind> _network() async {
    try {
      return await ref.read(networkKindProvider.future).timeout(const Duration(seconds: 1));
    } catch (_) {
      return NetworkKind.wifi;
    }
  }

  /// Wi-Fi ↔ mobile data while watching: show the data warning and use the quality
  /// chosen for that network (mobile data starts at Low).
  Future<void> _networkChanged(NetworkKind net) async {
    if (net == state.network || !_active) return;
    final q = await _preferredQuality(net, state.path == HubPath.remote);
    if (!ref.mounted) return;
    _s = state.copy(network: net);
    if (q != state.quality) {
      _s = state.copy(quality: q, estKbps: state.isSnapshots ? state.estKbps : qualityKbps[q]);
      try {
        await _source?.setQuality(q);
      } on ApiError {
        // Next start uses it.
      }
    }
  }

  Future<String> _preferredQuality(NetworkKind net, bool remote) async {
    final saved = await ref.read(secureStoreProvider).read('live.quality.${net.name}');
    if (saved != null && qualityKbps.containsKey(saved)) return saved;
    // Only if the home screen already has it; never start a second real-time connection here.
    final hubOnSim = ref.read(homeProvider(hubId).exists) && ref.read(homeProvider(hubId)).value?.hub.internet.path == 'sim';
    if (net == NetworkKind.mobile || (remote && hubOnSim)) return 'low';
    return remote ? 'low' : 'medium';
  }

  void _onPicture(LivePicture p) {
    _lastPicture = clock.now();
    _restarts = 0;
    _s = state.copy(picture: p, status: LiveStatus.playing, bytesUsed: _bytesBefore + (_source?.bytesReceived ?? 0));
  }

  void _onSourceError(Object e, int gen) {
    if (gen != _generation || !ref.mounted) return;
    if (_source?.transport == 'webrtc' && _lastPicture == null && !_fallback) {
      _fallback = true;
      unawaited(start());
      return;
    }
    _s = state.copy(status: LiveStatus.stalled);
  }

  Future<void> _beat(String sessionId, int gen) async {
    try {
      await _client?.heartbeat(sessionId);
    } on ApiError catch (e) {
      // The hub ended the session (restart, idle on its side): open a new one.
      if (e.code == 'NOT_FOUND' && gen == _generation) unawaited(_restart(gen));
    } catch (_) {}
  }

  void _check(int gen) {
    if (gen != _generation || !_active) return;
    final now = clock.now();
    final since = now.difference(_lastPicture ?? _startedAt);
    final snapshots = _source?.transport == 'snapshots';
    final stallAfter = snapshots ? _t.stallAfter * 2 : _t.stallAfter;
    if (_source?.transport == 'webrtc' && _lastPicture == null && since > _t.webrtcGiveUpAfter && !_fallback) {
      _fallback = true;
      unawaited(start());
      return;
    }
    if (since > _t.restartAfter) {
      unawaited(_restart(gen));
    } else if (since > stallAfter && state.status == LiveStatus.playing) {
      _s = state.copy(status: LiveStatus.stalled);
    }
  }

  bool _restarting = false;

  /// One restart at a time: the watchdog ticks on while we reconnect, and every extra restart
  /// would open another session on the hub (it allows only two live views in total).
  Future<void> _restart(int gen) async {
    if (gen != _generation || _restarting) return;
    _restarting = true;
    _watchdog?.cancel();
    try {
      if (++_restarts > 3) {
        await _stopSource();
        _s = state.copy(status: LiveStatus.error, error: ApiError(ApiError.network));
        return;
      }
      await _client?.reconnect();
      await start();
    } finally {
      _restarting = false;
    }
  }

  void _measure() {
    final b = _source?.bytesReceived ?? 0;
    final kbps = ((b - _lastBytes) * 8 / 1000 / _t.meterEvery.inMilliseconds * 1000).round();
    _lastBytes = b;
    _s = state.copy(measuredKbps: kbps, bytesUsed: _bytesBefore + b);
  }

  Future<void> _stopSource() async {
    _active = false;
    _heartbeat?.cancel();
    _watchdog?.cancel();
    _meter?.cancel();
    await cancelQuietly(_sub);
    _sub = null;
    final s = _source;
    _source = null;
    if (s != null) {
      _bytesBefore += s.bytesReceived;
      _lastBytes = 0;
      await s.stop();
    }
  }

  /// The app went to the background, or the screen was covered: stop using data.
  Future<void> pause() async {
    _generation++;
    await _stopSource();
    _s = state.copy(status: LiveStatus.paused);
  }

  Future<void> resume() async {
    if (state.status == LiveStatus.paused) await start();
  }

  bool _audio = false;
  LiveSession? _session;

  /// Turns sound on: restarts the stream with audio (WebRTC, also at home).
  Future<void> enableSound() async {
    if (state.sound) return;
    _audio = true;
    _fallback = false;
    await start();
  }

  /// Hold to talk: asks for the microphone the first time, then takes the talk turn.
  /// Throws [MicDenied], or ApiError TALK_BUSY while someone else talks.
  Future<void> startTalking() async {
    if (!state.sound) await enableSound();
    final gate = ref.read(permissionGateProvider);
    if (await gate.status(AppPermission.microphone) != PermissionResult.granted &&
        await gate.request(AppPermission.microphone) != PermissionResult.granted) {
      throw const MicDenied();
    }
    final source = _source, session = _session;
    if (source == null || session == null) throw ApiError(ApiError.network);
    await source.setMic(true);
    try {
      await (await _getClient()).talk(session.sessionId, on: true);
    } catch (_) {
      await source.setMic(false);
      rethrow;
    }
    _s = state.copy(talking: true);
  }

  Future<void> stopTalking() async {
    if (!state.talking) return;
    _s = state.copy(talking: false);
    await _source?.setMic(false);
    final session = _session;
    if (session == null) return;
    try {
      await (await _getClient()).talk(session.sessionId, on: false);
    } catch (_) {
      // The turn also ends with the session.
    }
  }

  /// Retry after an error (also tries the full stream again after a snapshot fallback).
  Future<void> retry() async {
    _fallback = false;
    _restarts = 0;
    await _client?.reconnect();
    await start();
  }

  Future<void> setQuality(String quality) async {
    if (!qualityKbps.containsKey(quality)) return;
    _s = state.copy(quality: quality, estKbps: state.isSnapshots ? state.estKbps : qualityKbps[quality]);
    await ref.read(secureStoreProvider).write('live.quality.${state.network.name}', quality);
    try {
      await _source?.setQuality(quality);
    } on ApiError {
      // Keeps playing at the old quality; the next start uses the new one.
    }
  }

  /// Saves the current picture (or a fresh snapshot from the hub) to the phone.
  Future<void> saveSnapshot() async {
    final p = state.picture;
    final bytes = p is FramePicture ? p.bytes : Uint8List.fromList(await (await _getClient()).snapshot(cameraId, maxWidth: 1280));
    final stamp = clock.now().toIso8601String().replaceAll(RegExp(r'[^0-9T]'), '').substring(0, 15);
    await ref.read(mediaSaverProvider).saveImage(bytes, 'sconce-$stamp');
  }

  /// Records a clip on the hub, waits for it, and saves it to the phone (contract 7.2, record).
  Future<void> recordClip({int seconds = 15}) async {
    if (state.recording) return;
    _s = state.copy(recording: true);
    File? file;
    try {
      final client = await _getClient();
      var ev = await client.record(cameraId, seconds: seconds);
      final end = clock.now().add(Duration(seconds: seconds + 20));
      while (!(ev.clip.available && ev.endedAt != null && !ev.endedAt!.isAfter(clock.now()))) {
        if (clock.now().isAfter(end)) throw ApiError(ApiError.timeout);
        await Future<void>.delayed(_t.clipPollEvery);
        ev = await client.event(ev.id);
      }
      final res = await client.send('GET', '/events/${ev.id}/clip.mp4');
      if (res.statusCode != 200) {
        await res.drain<void>();
        throw ApiError(ApiError.badResponse, status: res.statusCode);
      }
      final dir = await ref.read(tempDirProvider)();
      file = File('${dir.path}/sconce-${ev.id}.mp4');
      await res.pipe(file.openWrite());
      await ref.read(mediaSaverProvider).saveVideo(file.path);
    } finally {
      _s = state.copy(recording: false);
      try {
        await file?.delete();
      } catch (_) {}
    }
  }
}

final liveProvider = NotifierProvider.autoDispose.family<LiveController, LiveViewState, (String, String)>(LiveController.new);
