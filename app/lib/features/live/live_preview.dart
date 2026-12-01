// A small live picture for aiming a camera. On the home network it plays the hub's MJPEG
// stream; through the relay (no WebRTC player yet) it refreshes snapshots every 2 s.
// The full live view screen (zoom, record, quality) builds on this.
import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/errors.dart';
import '../../data/hub/hub_client.dart';
import '../../data/hub/hub_connection.dart';
import '../../data/hub/mjpeg.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../core/util/streams.dart';

class LivePreview extends StatefulWidget {
  const LivePreview({super.key, required this.client, required this.cameraId});
  final HubClient client;
  final String cameraId;

  @override
  State<LivePreview> createState() => _LivePreviewState();
}

class _LivePreviewState extends State<LivePreview> {
  Uint8List? _frame;
  Object? _error;
  String? _sessionId;
  Timer? _heartbeat, _snapshots;
  StreamSubscription<Uint8List>? _sub;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    setState(() => _error = null);
    try {
      await widget.client.endpoint();
      if (widget.client.path == HubPath.local) {
        await _startMjpeg();
      } else {
        _startSnapshots();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _startMjpeg() async {
    final s = await widget.client.startLive(widget.cameraId, transport: 'mjpeg', quality: 'medium');
    if (_stopped) {
      await widget.client.stopLive(s.sessionId);
      return;
    }
    _sessionId = s.sessionId;
    _heartbeat = Timer.periodic(Duration(seconds: s.heartbeatIntervalS), (_) {
      widget.client.heartbeat(s.sessionId).catchError((Object _) {});
    });
    final path = s.mjpegUrl!.replaceFirst('/api/v1', '');
    final res = await widget.client.send('GET', path);
    if (res.statusCode != 200) throw ApiError(ApiError.badResponse, status: res.statusCode);
    _sub = res.transform(const MjpegDecoder()).listen(
      (f) {
        if (mounted) setState(() => _frame = f);
      },
      onError: (Object e) {
        if (mounted) setState(() => _error = e);
      },
    );
  }

  void _startSnapshots() {
    Future<void> grab() async {
      try {
        final b = await widget.client.snapshot(widget.cameraId);
        if (mounted) setState(() => _frame = Uint8List.fromList(b));
      } catch (e) {
        if (mounted && _frame == null) setState(() => _error = e);
      }
    }

    unawaited(grab());
    _snapshots = Timer.periodic(const Duration(seconds: 2), (_) => grab());
  }

  @override
  void dispose() {
    _stopped = true;
    _heartbeat?.cancel();
    _snapshots?.cancel();
    unawaited(cancelQuietly(_sub));
    final id = _sessionId;
    if (id != null) unawaited(widget.client.stopLive(id).catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: Colors.black,
          child: _frame != null
              ? Image.memory(_frame!, fit: BoxFit.contain, gaplessPlayback: true, semanticLabel: l.liveVideo)
              : _error != null
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(l.liveFailed, style: const TextStyle(color: Colors.white)),
                        TextButton(onPressed: _start, child: Text(l.commonTryAgain, style: TextStyle(color: scheme.inversePrimary))),
                      ]),
                    )
                  : Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(height: 12),
                        Text(l.liveConnecting, style: const TextStyle(color: Colors.white)),
                      ]),
                    ),
        ),
      ),
    );
  }
}
