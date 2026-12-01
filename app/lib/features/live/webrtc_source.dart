// Live video through the relay with WebRTC (docs/api-contract.md section 7.6).
//
// NOT YET RUN ON A PHONE: this container cannot build the app. The hub side of this exchange
// is tested in Go with a real WebRTC client (mock_hub/internal/e2e). If WebRTC does not connect
// within a few seconds the controller falls back to snapshots.
import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../data/hub/hub_client.dart';
import '../../data/models/models.dart';
import '../../data/relay/relay_api.dart';
import 'live_sources.dart';

class WebRtcSource implements LiveSource {
  WebRtcSource(this.client, this.relay, this.cameraId, {this.audio = false});
  final HubClient client;
  final RelayApi relay;
  final String cameraId;

  /// Sound both ways (contract 7.6a). Listening needs no permission; the microphone is only
  /// opened when the person first holds Talk.
  final bool audio;
  RTCRtpSender? _audioSender;
  MediaStream? _micStream;

  final _pictures = StreamController<LivePicture>.broadcast();
  RTCPeerConnection? _pc;
  RTCVideoRenderer? _renderer;
  LiveSession? _session;
  Timer? _stats;
  int _bytes = 0;
  num _framesDecoded = 0;

  @override
  String get transport => 'webrtc';
  @override
  Stream<LivePicture> get pictures => _pictures.stream;
  @override
  int get bytesReceived => _bytes;

  @override
  Future<LiveSession?> start(String quality) async {
    final ice = await relay.iceServers();
    final pc = await createPeerConnection({
      'sdpSemantics': 'unified-plan',
      'iceServers': [
        for (final s in ice) {'urls': s.urls, 'username': ?s.username, 'credential': ?s.credential},
      ],
    });
    _pc = pc;
    final renderer = RTCVideoRenderer();
    await renderer.initialize();
    _renderer = renderer;

    await pc.addTransceiver(kind: RTCRtpMediaType.RTCRtpMediaTypeVideo, init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly));
    if (audio) {
      // The camera's microphone plays as it arrives; our sending side stays empty until Talk.
      final t = await pc.addTransceiver(kind: RTCRtpMediaType.RTCRtpMediaTypeAudio, init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv));
      _audioSender = t.sender;
    }
    pc.onTrack = (e) {
      if (e.track.kind == 'video' && e.streams.isNotEmpty) renderer.srcObject = e.streams.first;
    };
    pc.onConnectionState = (s) {
      if (s == RTCPeerConnectionState.RTCPeerConnectionStateFailed) _pictures.addError(StateError('webrtc failed'));
    };

    // Non-trickle: gather candidates first, then send one offer (contract 7.6).
    final gathered = Completer<void>();
    pc.onIceGatheringState = (s) {
      if (s == RTCIceGatheringState.RTCIceGatheringStateComplete && !gathered.isCompleted) gathered.complete();
    };
    await pc.setLocalDescription(await pc.createOffer({}));
    await gathered.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    final offer = await pc.getLocalDescription();

    final s = await client.startLive(cameraId, transport: 'webrtc', quality: quality, sdpOffer: offer!.sdp, audio: audio);
    _session = s;
    await pc.setRemoteDescription(RTCSessionDescription(s.sdpAnswer, 'answer'));

    // A frame counter from stats drives the stall detector and the data meter.
    _stats = Timer.periodic(const Duration(seconds: 1), (_) => _readStats());
    return s;
  }

  Future<void> _readStats() async {
    final pc = _pc, r = _renderer;
    if (pc == null || r == null) return;
    try {
      for (final rep in await pc.getStats()) {
        if (rep.type != 'inbound-rtp' || rep.values['kind'] != 'video') continue;
        _bytes = (rep.values['bytesReceived'] as num?)?.toInt() ?? _bytes;
        final decoded = (rep.values['framesDecoded'] as num?) ?? 0;
        if (decoded > _framesDecoded) {
          _framesDecoded = decoded;
          _pictures.add(RendererPicture(r));
        }
      }
    } catch (_) {}
  }

  @override
  Future<void> setQuality(String quality) async {
    final s = _session;
    if (s != null) await client.setLiveQuality(s.sessionId, quality);
  }

  @override
  Future<void> setMic(bool on) async {
    final sender = _audioSender;
    if (sender == null) return;
    if (on && _micStream == null) {
      final mic = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': false});
      _micStream = mic;
      await sender.replaceTrack(mic.getAudioTracks().first);
    }
    for (final t in _micStream?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      t.enabled = on;
    }
  }

  @override
  Future<void> stop() async {
    _stats?.cancel();
    final mic = _micStream;
    _micStream = null;
    _audioSender = null;
    for (final t in mic?.getTracks() ?? const <MediaStreamTrack>[]) {
      await t.stop();
    }
    await mic?.dispose();
    final s = _session;
    _session = null;
    if (s != null) {
      try {
        await client.stopLive(s.sessionId);
      } catch (_) {}
    }
    await _pc?.close();
    _pc = null;
    final r = _renderer;
    _renderer = null;
    r?.srcObject = null;
    await r?.dispose();
  }
}
