import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/errors.dart';
import '../../data/models/models.dart' hide Clip;
import '../../l10n/gen/app_localizations.dart';
import '../home/home_screen.dart' show modeName;
import '../live/live_controller.dart' show MediaSaver, SaveDenied, mediaSaverProvider, tempDirProvider;
import 'event_text.dart';
import 'events_controller.dart';

/// Plays a clip from a URL. Tests replace it (no video plugin in tests).
typedef ClipPlayerBuilder = Widget Function(BuildContext context, Uri url);
final clipPlayerBuilderProvider = Provider<ClipPlayerBuilder>((ref) => (context, url) => ClipPlayer(url: url));

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.hubId, required this.eventId});
  final String hubId, eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ev = ref.watch(eventProvider((hubId, eventId)));
    return switch (ev) {
      AsyncData(:final value) => _Detail(hubId: hubId, event: value),
      AsyncError(:final error) => Scaffold(appBar: AppBar(), body: ErrorView(error: error, onRetry: () => ref.invalidate(eventProvider((hubId, eventId))))),
      _ => Scaffold(appBar: AppBar(title: Text(l.eventsTitle)), body: const LoadingView()),
    };
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.hubId, required this.event});
  final String hubId;
  final HubEvent event;
  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  bool _busy = false;

  void _say(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t)));
  }

  Future<void> _withClip(Future<void> Function(File f) use) async {
    setState(() => _busy = true);
    File? f;
    try {
      final client = await ref.read(hubClientProvider(widget.hubId).future);
      f = await downloadClip(client, widget.event.id, await ref.read(tempDirProvider)());
      await use(f);
    } finally {
      if (mounted) setState(() => _busy = false);
      try {
        await f?.delete();
      } catch (_) {}
    }
  }

  Future<void> _download() async {
    final l = AppLocalizations.of(context);
    final MediaSaver saver = ref.read(mediaSaverProvider);
    try {
      await _withClip((f) => saver.saveVideo(f.path));
      _say(l.liveClipSaved);
    } on SaveDenied {
      _say(l.liveSaveDenied);
    } catch (e) {
      _say(errorMessage(l, e));
    }
  }

  Future<void> _share(String source) async {
    final l = AppLocalizations.of(context);
    final text = l.evShareText(source, fullTimeText(context, widget.event.startedAt));
    final share = ref.read(fileSharerProvider);
    try {
      await _withClip((f) => share(f.path, text));
    } catch (e) {
      _say(errorMessage(l, e));
    }
  }

  Future<void> _important(bool v) async {
    final l = AppLocalizations.of(context);
    try {
      final client = await ref.read(hubClientProvider(widget.hubId).future);
      await client.markImportant(widget.event.id, v);
      if (!mounted) return; // left the screen while the hub answered
      ref.invalidate(eventProvider((widget.hubId, widget.event.id)));
    } on ApiError catch (e) {
      _say(e.code == 'IMPORTANT_LIMIT' ? l.evImportantLimit : errorMessage(l, e));
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.evDeleteTitle),
        content: Text(l.evDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
          TextButton(key: const Key('confirm-delete'), onPressed: () => Navigator.pop(c, true), child: Text(l.evDelete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final client = await ref.read(hubClientProvider(widget.hubId).future);
      await client.deleteEvent(widget.event.id);
      if (!mounted) return;
      _say(l.evDeleted);
      context.pop();
    } catch (e) {
      _say(errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = widget.event;
    final role = ref.watch(myHubsProvider).value?.where((h) => h.hubId == widget.hubId).firstOrNull?.role ?? 'viewer';
    final canEdit = role == 'owner' || role == 'admin';
    final cameras = ref.watch(eventsProvider(widget.hubId)).value?.cameras ?? const {};
    final source = eventSource(l, e, cameras);
    final gateway = ref.watch(clipGatewayProvider(widget.hubId));
    final t = Theme.of(context).textTheme;

    Widget media;
    if (e.clip.available) {
      media = switch (gateway) {
        AsyncData(:final value) => ref.watch(clipPlayerBuilderProvider)(context, value.clipUrl(e.id)),
        AsyncError() => Center(child: Text(l.evClipFailed, style: const TextStyle(color: Colors.white))),
        _ => const Center(child: CircularProgressIndicator(color: Colors.white)),
      };
    } else if (e.thumbnail) {
      final img = ref.watch(thumbnailProvider((widget.hubId, e.id))).value;
      media = img == null ? const SizedBox.expand() : Image.memory(img, fit: BoxFit.contain);
    } else {
      media = Center(child: Icon(eventIcon(e.type), size: 56, color: Colors.white70));
    }

    final rows = <(String, String)>[
      (l.evDetailType, eventWhat(l, e.type, e.labels)),
      (l.evDetailCamera, source),
      (l.evDetailTime, fullTimeText(context, e.startedAt)),
      if (e.clip.available) (l.evDetailLength, l.evSeconds(e.clip.durationS)),
      (l.evDetailMode, modeName(l, e.modeAtEvent)),
      (l.evDetailAlert, e.alerted ? l.evYes : l.evNo),
      if (e.backedUp) (l.evDetailBackup, l.evYes),
    ];

    return Scaffold(
      appBar: AppBar(title: Text('$source · ${timeText(context, e.startedAt)}')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: AspectRatio(aspectRatio: 16 / 9, child: ColoredBox(color: Colors.black, child: media))),
          if (!e.clip.available && e.thumbnail == false) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.evNoClip, style: t.bodyMedium)),
          const SizedBox(height: 12),
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          Card(
            child: Column(children: [
              for (final r in rows)
                ListTile(
                  dense: true,
                  title: Text(r.$1, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  trailing: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 220), child: Text(r.$2, textAlign: TextAlign.end, style: t.bodyLarge)),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (e.clip.available) ...[
              OutlinedButton.icon(key: const Key('download'), onPressed: _busy ? null : _download, icon: const Icon(Icons.download), label: Text(l.evDownload)),
              OutlinedButton.icon(key: const Key('share'), onPressed: _busy ? null : () => _share(source), icon: const Icon(Icons.share_outlined), label: Text(l.evShare)),
            ],
            if (canEdit && e.clip.available)
              OutlinedButton.icon(
                key: const Key('important'),
                onPressed: () => _important(!e.important),
                icon: Icon(e.important ? Icons.star : Icons.star_border),
                label: Text(e.important ? l.evUnmarkImportant : l.evMarkImportant),
              ),
            if (canEdit)
              OutlinedButton.icon(key: const Key('delete'), onPressed: _delete, icon: const Icon(Icons.delete_outline), label: Text(l.evDelete)),
          ].map((w) => SizedBox(width: (MediaQuery.sizeOf(context).width - 40) / 2, child: w)).toList()),
          if (e.cameraId != null && !e.cameraRemoved) ...[
            const SizedBox(height: 16),
            FilledButton.icon(key: const Key('watch-live'), onPressed: () => context.push('/live/${widget.hubId}/${e.cameraId}'), icon: const Icon(Icons.videocam_outlined), label: Text(l.evWatchLive)),
          ],
        ]),
      ),
    );
  }
}

/// video_player with simple controls: play/pause, scrubbing, time.
class ClipPlayer extends StatefulWidget {
  const ClipPlayer({super.key, required this.url});
  final Uri url;
  @override
  State<ClipPlayer> createState() => _ClipPlayerState();
}

class _ClipPlayerState extends State<ClipPlayer> {
  late final VideoPlayerController _c = VideoPlayerController.networkUrl(widget.url);
  Object? _error;

  @override
  void initState() {
    super.initState();
    _c.initialize().then((_) {
      if (mounted) setState(() {});
      unawaited(_c.play());
    }, onError: (Object e) {
      if (mounted) setState(() => _error = e);
    });
  }

  @override
  void dispose() {
    unawaited(_c.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_error != null) return Center(child: Text(l.evClipFailed, style: const TextStyle(color: Colors.white)));
    if (!_c.value.isInitialized) return const Center(child: CircularProgressIndicator(color: Colors.white));
    return Stack(fit: StackFit.expand, children: [
      Center(child: AspectRatio(aspectRatio: _c.value.aspectRatio, child: VideoPlayer(_c))),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: ColoredBox(
          color: Colors.black45,
          child: Row(children: [
            ValueListenableBuilder(
              valueListenable: _c,
              builder: (_, v, _) => IconButton(
                color: Colors.white,
                tooltip: v.isPlaying ? 'Pause' : 'Play',
                icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () => v.isPlaying ? _c.pause() : _c.play(),
              ),
            ),
            Expanded(child: VideoProgressIndicator(_c, allowScrubbing: true, padding: const EdgeInsets.symmetric(vertical: 16))),
            const SizedBox(width: 12),
          ]),
        ),
      ),
    ]);
  }
}
