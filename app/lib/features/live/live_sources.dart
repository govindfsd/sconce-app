// Where live pictures come from. The controller does not care which one it has.
//  - MJPEG: on the home network, straight from the hub (lowest delay, no transcoding).
//  - WebRTC: through the relay; the hub converts MJPEG to H.264 (contract 7.6).
//  - Snapshots: a picture every 2 s, when WebRTC cannot connect (or as a last resort).
import 'dart:async';
import 'dart:typed_data';

import '../../data/errors.dart';
import '../../data/hub/hub_client.dart';
import '../../data/hub/mjpeg.dart';
import '../../data/models/models.dart';
import '../../core/util/streams.dart';

/// Something the screen can draw.
sealed class LivePicture {
  const LivePicture();
}

/// A JPEG frame (MJPEG or snapshot).
class FramePicture extends LivePicture {
  const FramePicture(this.bytes);
  final Uint8List bytes;
}

/// A platform video view (WebRTC). [view] is the renderer the screen wraps in a video widget.
class RendererPicture extends LivePicture {
  const RendererPicture(this.view);
  final Object view;
}

abstract class LiveSource {
  /// `mjpeg`, `webrtc` or `snapshots`.
  String get transport;

  /// Starts and returns the hub's live session (null for snapshots, which need none).
  /// Throws [ApiError] (e.g. STREAM_BUSY, CAMERA_OFFLINE).
  Future<LiveSession?> start(String quality);

  /// Pictures as they arrive. For a renderer, each event also means "a frame was decoded".
  Stream<LivePicture> get pictures;

  /// Video bytes received so far (for the data meter).
  int get bytesReceived;

  Future<void> setQuality(String quality);
  Future<void> stop();

  /// Phone microphone to the camera speaker (WebRTC with audio only; others ignore it).
  Future<void> setMic(bool on);
}

/// MJPEG from the hub on the home network.
class MjpegSource implements LiveSource {
  MjpegSource(this.client, this.cameraId);
  final HubClient client;
  final String cameraId;
  final _pictures = StreamController<LivePicture>.broadcast();
  StreamSubscription<Uint8List>? _sub;
  LiveSession? _session;
  int _bytes = 0;

  @override
  String get transport => 'mjpeg';
  @override
  Stream<LivePicture> get pictures => _pictures.stream;
  @override
  int get bytesReceived => _bytes;

  @override
  Future<LiveSession?> start(String quality) async {
    final s = await client.startLive(cameraId, transport: 'mjpeg', quality: quality);
    _session = s;
    final res = await client.send('GET', s.mjpegUrl!.replaceFirst('/api/v1', ''));
    if (res.statusCode != 200) {
      await res.drain<void>();
      throw ApiError(ApiError.badResponse, status: res.statusCode);
    }
    final counted = res.map((chunk) {
      _bytes += chunk.length;
      return chunk;
    });
    _sub = counted.transform(const MjpegDecoder()).listen(
      (f) => _pictures.add(FramePicture(f)),
      onError: (Object e) => _pictures.addError(e),
      onDone: () => _pictures.addError(ApiError(ApiError.network)),
    );
    return s;
  }

  @override
  Future<void> setQuality(String quality) async {
    final s = _session;
    if (s != null) await client.setLiveQuality(s.sessionId, quality);
  }

  @override
  Future<void> setMic(bool on) async {}

  @override
  Future<void> stop() async {
    final sub = _sub, s = _session;
    _sub = null;
    _session = null;
    // Tell the hub first: it ends the stream at once. Closing our side of a stream that is still
    // sending can take a while, and until the hub hears, the session counts against its two live
    // views: a new start (restart, quality change, another phone) would get STREAM_BUSY.
    if (s != null) {
      try {
        await client.stopLive(s.sessionId);
      } catch (_) {}
    }
    await cancelQuietly(sub).timeout(const Duration(seconds: 2), onTimeout: () {});
  }
}

/// A snapshot every [every]. Used when no stream can be opened.
class SnapshotSource implements LiveSource {
  SnapshotSource(this.client, this.cameraId, {this.every = const Duration(seconds: 2)});
  final HubClient client;
  final String cameraId;
  final Duration every;
  final _pictures = StreamController<LivePicture>.broadcast();
  Timer? _timer;
  int _bytes = 0;

  @override
  String get transport => 'snapshots';
  @override
  Stream<LivePicture> get pictures => _pictures.stream;
  @override
  int get bytesReceived => _bytes;

  Future<void> _grab() async {
    try {
      final b = await client.snapshot(cameraId);
      _bytes += b.length;
      _pictures.add(FramePicture(Uint8List.fromList(b)));
    } catch (e) {
      _pictures.addError(e);
    }
  }

  @override
  Future<LiveSession?> start(String quality) async {
    // Fail fast if the camera is unreachable, so the screen can say so.
    final b = await client.snapshot(cameraId);
    _bytes += b.length;
    _pictures.add(FramePicture(Uint8List.fromList(b)));
    _timer = Timer.periodic(every, (_) => _grab());
    return null;
  }

  @override
  Future<void> setQuality(String quality) async {}

  @override
  Future<void> setMic(bool on) async {}

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }
}
