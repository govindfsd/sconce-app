import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' show RTCVideoRenderer, RTCVideoView;
import 'package:material_ui/material_ui.dart';

import '../../core/util/messages.dart';
import '../../data/errors.dart';
import '../../data/hub/hub_connection.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';
import '../settings/device_settings_screens.dart' show setCameraPrivacy;
import '../../data/models/models.dart' show Camera, SpokenMessage;
import '../../app/providers.dart' show AppContainer, hubClientProvider;
import 'live_controller.dart';
import 'live_sources.dart';

String liveErrorText(AppLocalizations l, Object? e) => switch (e) {
      ApiError(code: 'STREAM_BUSY') => l.liveBusy,
      ApiError(code: 'CAMERA_OFFLINE') => l.liveCameraOffline,
      ApiError(code: 'CAMERA_PRIVATE') => l.privacyLiveOff,
      ApiError(code: 'TALK_BUSY') => l.soundTalkBusy,
      null => l.liveFailed,
      _ => errorMessage(l, e),
    };

String qualityName(AppLocalizations l, String q) => switch (q) { 'high' => l.liveQualityHigh, 'medium' => l.liveQualityMedium, _ => l.liveQualityLow };

String _mb(double v) => v < 10 ? v.toStringAsFixed(1) : v.round().toString();

class LiveScreen extends ConsumerStatefulWidget {
  const LiveScreen({super.key, required this.hubId, required this.cameraId});
  final String hubId, cameraId;

  @override
  ConsumerState<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends ConsumerState<LiveScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _forcedLandscape = false;

  (String, String) get _key => (widget.hubId, widget.cameraId);

  @override
  void initState() {
    super.initState();
    // Leaving the app stops the stream: SIM data costs money.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(liveProvider(_key).notifier).start();
    });
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(liveProvider(_key).notifier).pause(),
      onShow: () => ref.read(liveProvider(_key).notifier).resume(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_forcedLandscape) unawaited(SystemChrome.setPreferredOrientations(DeviceOrientation.values));
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  Future<void> _toggleFullScreen(bool landscape) async {
    _forcedLandscape = !landscape;
    await SystemChrome.setPreferredOrientations(
      landscape ? [DeviceOrientation.portraitUp] : [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    );
    if (landscape) await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _snapshot() async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(liveProvider(_key).notifier).saveSnapshot();
      _say(l.liveSaved);
    } on SaveDenied {
      _say(l.liveSaveDenied);
    } catch (e) {
      _say(errorMessage(l, e));
    }
  }

  Future<void> _record() async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(liveProvider(_key).notifier).recordClip();
      if (mounted) _say(l.liveClipSaved);
    } on SaveDenied {
      if (mounted) _say(l.liveSaveDenied);
    } catch (e) {
      if (mounted) _say(liveErrorText(l, e));
    }
  }

  Future<void> _qualitySheet(LiveViewState s) async {
    final l = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(l.liveQuality, style: Theme.of(c).textTheme.titleLarge)),
            RadioGroup<String>(
              groupValue: s.quality,
              onChanged: (v) => Navigator.pop(c, v),
              child: Column(children: [
                for (final q in ['low', 'medium', 'high'])
                  RadioListTile<String>(
                    key: Key('quality-$q'),
                    value: q,
                    title: Text(qualityName(l, q)),
                    subtitle: Text(l.liveQualityPerMinute(qualityName(l, q), _mb(mbPerMinute(qualityKbps[q]!)))),
                  ),
              ]),
            ),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(l.liveQualityNote, style: Theme.of(c).textTheme.bodyMedium)),
          ]),
        ),
      ),
    );
    if (picked != null) await ref.read(liveProvider(_key).notifier).setQuality(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(liveProvider(_key));
    final c = ref.read(liveProvider(_key).notifier);
    // Name and night vision come from the home screen's live camera state when available.
    final cam = ref.watch(homeProvider(widget.hubId)).value?.cameras.where((x) => x.id == widget.cameraId).firstOrNull;
    final night = cam?.nightVision ?? s.nightVision;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    if (cam != null && cam.privacy) {
      final canEdit = ref.watch(homeProvider(widget.hubId)).value?.canChangeMode ?? false;
      return Scaffold(appBar: AppBar(title: Text(cam.name)), body: _PrivacyView(camera: cam, canTurnOn: canEdit, onTurnOn: () async {
        if (await setCameraPrivacy(context, ref, widget.hubId, cam, privacy: false)) await c.retry();
      }));
    }

    final video = LiveVideo(state: s, nightVision: night, onRetry: c.retry);

    if (landscape) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(fit: StackFit.expand, children: [
          video,
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                key: const Key('exit-full-screen'),
                color: Colors.white,
                tooltip: l.liveExitFullScreen,
                icon: const Icon(Icons.fullscreen_exit),
                onPressed: () => _toggleFullScreen(true),
              ),
            ),
          ),
        ]),
      );
    }

    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(cam?.name ?? '')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: AspectRatio(aspectRatio: 16 / 9, child: video)),
          const SizedBox(height: 12),
          if (s.isSnapshots)
            Card(
              child: ListTile(
                leading: const Icon(Icons.speed),
                title: Text(l.liveSnapshotsOnly),
                trailing: TextButton(onPressed: c.retry, child: Text(l.liveTryFullVideo)),
              ),
            ),
          Card(
            child: Column(children: [
              ListTile(
                key: const Key('quality'),
                leading: const Icon(Icons.hd_outlined),
                title: Text(l.liveQuality),
                subtitle: Text(l.liveQualityPerMinute(qualityName(l, s.quality), _mb(mbPerMinute(s.estKbps)))),
                trailing: const Icon(Icons.chevron_right),
                enabled: !s.isSnapshots,
                onTap: () => _qualitySheet(s),
              ),
              if (s.onMobileData)
                ListTile(
                  leading: const Icon(Icons.signal_cellular_alt),
                  title: Text(l.liveMobileData(_mb(mbPerMinute(s.estKbps)))),
                  subtitle: Text(l.liveDataUsed(_mb(s.bytesUsed / 1e6))),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: _Action(
                key: const Key('snapshot'),
                icon: Icons.photo_camera_outlined,
                label: l.liveSnapshot,
                onTap: s.status == LiveStatus.playing || s.status == LiveStatus.stalled ? _snapshot : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Action(
                key: const Key('record'),
                icon: s.recording ? Icons.hourglass_top : Icons.fiber_manual_record_outlined,
                label: s.recording ? l.liveRecording : l.liveRecord,
                onTap: s.recording ? null : _record,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Action(key: const Key('full-screen'), icon: Icons.fullscreen, label: l.liveFullScreen, onTap: () => _toggleFullScreen(false)),
            ),
          ]),
          const SizedBox(height: 8),
          if (s.path != null)
            Text(s.path == HubPath.local ? l.pathLocal : l.pathRemote, style: t.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          SoundCard(hubId: widget.hubId, cameraId: widget.cameraId, state: s, camera: cam),
        ]),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(72), padding: const EdgeInsets.symmetric(horizontal: 4)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
        ]),
      );
}

/// The picture with zoom, status overlays and chips. Used in portrait and full screen.
class LiveVideo extends StatelessWidget {
  const LiveVideo({super.key, required this.state, required this.nightVision, required this.onRetry});
  final LiveViewState state;
  final bool nightVision;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = state.picture;
    final picture = switch (p) {
      FramePicture(:final bytes) => Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true, semanticLabel: l.liveVideo),
      RendererPicture(:final view) when view is RTCVideoRenderer => RTCVideoView(view),
      _ => const SizedBox.expand(),
    };
    final overlay = switch (state.status) {
      LiveStatus.connecting when p == null => _Overlay(spinner: true, text: l.liveConnecting),
      LiveStatus.connecting || LiveStatus.stalled => _Overlay(spinner: true, text: l.liveReconnecting, dim: true),
      LiveStatus.paused => _Overlay(text: l.livePaused, dim: true),
      LiveStatus.error => _Overlay(text: liveErrorText(l, state.error), action: l.commonTryAgain, onAction: onRetry, dim: true),
      LiveStatus.playing => null,
    };
    return ColoredBox(
      color: Colors.black,
      child: Stack(fit: StackFit.expand, children: [
        InteractiveViewer(minScale: 1, maxScale: 4, child: Center(child: picture)),
        ?overlay,
        Positioned(
          left: 8,
          top: 8,
          right: 8,
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            if (nightVision) _Chip(icon: Icons.nightlight_round, text: l.cameraNightVision),
            if (state.path != null)
              _Chip(icon: state.path == HubPath.local ? Icons.home_outlined : Icons.public, text: state.path == HubPath.local ? l.pathLocal : l.pathRemote),
            if (state.status == LiveStatus.playing && state.measuredKbps != null && state.estKbps > 0 && state.measuredKbps! < state.estKbps * 0.4)
              _Chip(icon: Icons.speed, text: l.liveSlow),
          ]),
        ),
      ]),
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.text, this.spinner = false, this.action, this.onAction, this.dim = false});
  final String text;
  final bool spinner, dim;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: ColoredBox(
          color: dim ? Colors.black54 : Colors.transparent,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (spinner) const Padding(padding: EdgeInsets.only(bottom: 12), child: CircularProgressIndicator(color: Colors.white)),
                Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
                if (action != null) ...[
                  const SizedBox(height: 8),
                  FilledButton(key: const Key('live-retry'), style: FilledButton.styleFrom(minimumSize: const Size(140, 48)), onPressed: onAction, child: Text(action!)),
                ],
              ]),
            ),
          ),
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ]),
      );
}

/// The camera is off for privacy: say so plainly, and let an admin turn it back on.
class _PrivacyView extends StatelessWidget {
  const _PrivacyView({required this.camera, required this.canTurnOn, required this.onTurnOn});
  final Camera camera;
  final bool canTurnOn;
  final Future<void> Function() onTurnOn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Icon(Icons.videocam_off_outlined, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(l.privacyLiveTitle(camera.name), style: t.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(l.privacyLiveBody, style: t.bodyLarge, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          if (canTurnOn)
            FilledButton.icon(key: const Key('privacy-turn-on'), onPressed: onTurnOn, icon: const Icon(Icons.videocam_outlined), label: Text(l.privacyTurnOn))
          else
            Text(l.privacyAskAdmin, style: t.bodyMedium, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

/// Listen, hold to talk, siren and recorded messages (contract 7.6a).
class SoundCard extends ConsumerStatefulWidget {
  const SoundCard({super.key, required this.hubId, required this.cameraId, required this.state, required this.camera});
  final String hubId, cameraId;
  final LiveViewState state;
  final Camera? camera;
  @override
  ConsumerState<SoundCard> createState() => _SoundCardState();
}

class _SoundCardState extends ConsumerState<SoundCard> {
  bool _held = false;

  LiveController get _c => ref.read(liveProvider((widget.hubId, widget.cameraId)).notifier);

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _talkDown() async {
    final l = AppLocalizations.of(context);
    setState(() => _held = true);
    try {
      await _c.startTalking();
      // Let go before the turn arrived: give it straight back.
      if (!_held) await _c.stopTalking();
    } on MicDenied {
      _say(l.soundMicDenied);
    } catch (e) {
      _say(liveErrorText(l, e));
    }
  }

  Future<void> _talkUp() async {
    setState(() => _held = false);
    await _c.stopTalking();
  }

  Future<void> _siren() async {
    final l = AppLocalizations.of(context);
    final cam = widget.camera;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.soundSirenTitle(cam?.name ?? '')),
        content: Text(l.soundSirenBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.commonCancel)),
          TextButton(key: const Key('siren-confirm'), onPressed: () => Navigator.pop(d, true), child: Text(l.soundSirenPlay)),
        ],
      ),
    );
    if (ok != true) return;
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      await (await ref.read(hubClientProvider(widget.hubId).future)).playSiren(widget.cameraId);
      app.invalidate(homeProvider(widget.hubId));
    } catch (e) {
      if (mounted) _say(liveErrorText(l, e));
    }
  }

  Future<void> _stopSound() async {
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      await (await ref.read(hubClientProvider(widget.hubId).future)).stopSound(widget.cameraId);
      app.invalidate(homeProvider(widget.hubId));
    } catch (e) {
      if (mounted) _say(errorMessage(AppLocalizations.of(context), e));
    }
  }

  Future<void> _message() async {
    final l = AppLocalizations.of(context);
    final client = await ref.read(hubClientProvider(widget.hubId).future);
    if (!mounted) return;
    final picked = await showModalBottomSheet<SpokenMessage>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: FutureBuilder<List<SpokenMessage>>(
          future: client.messages(),
          builder: (c, snap) => switch (snap) {
            AsyncSnapshot(hasError: true) => Padding(padding: const EdgeInsets.all(24), child: Text(errorMessage(l, snap.error!))),
            AsyncSnapshot(:final data?) when data.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Text(l.soundNoMessages)),
            AsyncSnapshot(:final data?) => ListView(shrinkWrap: true, children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(l.soundPlayMessage, style: Theme.of(c).textTheme.titleLarge)),
                for (final m in data)
                  ListTile(
                    key: Key('message-${m.id}'),
                    leading: const Icon(Icons.record_voice_over_outlined),
                    title: Text(m.name),
                    subtitle: Text(l.soundSeconds(m.durationS.round())),
                    onTap: () => Navigator.pop(c, m),
                  ),
              ]),
            _ => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          },
        ),
      ),
    );
    if (picked == null) return;
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      await client.playMessage(widget.cameraId, picked.id);
      app.invalidate(homeProvider(widget.hubId));
    } catch (e) {
      if (mounted) _say(liveErrorText(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.state;
    final cam = widget.camera;
    final playing = cam?.sound;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.soundTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (!s.sound)
            OutlinedButton.icon(
              key: const Key('sound-on'),
              onPressed: s.status == LiveStatus.error ? null : _c.enableSound,
              icon: const Icon(Icons.volume_up_outlined),
              label: Text(l.soundTurnOn),
            )
          else ...[
            Text(l.soundListening, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            // Hold to talk: pressing takes the turn, letting go gives it back.
            Listener(
              onPointerDown: (_) => _talkDown(),
              onPointerUp: (_) => _talkUp(),
              onPointerCancel: (_) => _talkUp(),
              child: Semantics(
                button: true,
                label: l.soundHoldToTalk,
                child: AnimatedContainer(
                  key: const Key('talk'),
                  duration: const Duration(milliseconds: 120),
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: s.talking ? scheme.primary : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(36),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(s.talking ? Icons.mic : Icons.mic_none, color: s.talking ? scheme.onPrimary : scheme.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Text(s.talking ? l.soundTalking : l.soundHoldToTalk,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: s.talking ? scheme.onPrimary : scheme.onPrimaryContainer)),
                  ]),
                ),
              ),
            ),
          ],
          if ((cam?.talking ?? false) && !s.talking) ...[
            const SizedBox(height: 8),
            Text(l.soundSomeoneTalking, style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: 8),
          if (playing != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(playing.sound == 'siren' ? Icons.campaign : Icons.record_voice_over, color: scheme.error),
              title: Text(playing.sound == 'siren' ? l.soundSirenPlaying : l.soundMessagePlaying),
              // A fixed size: the app's buttons are full width by default, which a tile cannot hold.
              trailing: FilledButton.tonal(
                key: const Key('sound-stop'),
                style: FilledButton.styleFrom(minimumSize: const Size(96, 48)),
                onPressed: _stopSound,
                child: Text(l.soundStop),
              ),
            )
          else
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('siren'),
                  onPressed: cam?.online == true ? _siren : null,
                  icon: const Icon(Icons.campaign_outlined),
                  label: Text(l.soundSiren),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('message'),
                  onPressed: cam?.online == true ? _message : null,
                  icon: const Icon(Icons.record_voice_over_outlined),
                  label: Text(l.soundMessage),
                ),
              ),
            ]),
        ]),
      ),
    );
  }
}
