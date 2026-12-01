// All cameras at once (Phase 3). The Pi Zero 2 W streams only two live views, so the grid shows
// fresh pictures instead: every 2 s on home Wi-Fi, every 10 s through the internet (SIM data and
// relay costs). Tap a camera for full live view.
import 'dart:async';
import 'dart:typed_data';

import 'package:clock/clock.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/hub/hub_connection.dart';
import '../../data/models/models.dart' show Camera;
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';

/// How often the grid refreshes, by path.
Duration gridEvery(HubPath? path) => path == HubPath.local ? const Duration(seconds: 2) : const Duration(seconds: 10);

class GridScreen extends ConsumerStatefulWidget {
  const GridScreen({super.key, required this.hubId});
  final String hubId;
  @override
  ConsumerState<GridScreen> createState() => _GridScreenState();
}

class _GridScreenState extends ConsumerState<GridScreen> {
  final _pictures = <String, Uint8List>{};
  final _at = <String, DateTime>{};
  Timer? _timer;
  bool _busy = false;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // Leaving the app stops the refresh (data costs money).
    _life = AppLifecycleListener(onHide: () => _timer?.cancel(), onShow: _schedule);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
      _schedule();
    });
  }

  DateTime? _last;

  /// Ticks every 2 s; refreshes when the interval for the current path has passed, and only
  /// while this screen is on top (not under live view: that would cost data and load the hub).
  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final every = gridEvery(ref.read(homeProvider(widget.hubId)).value?.path);
      if (_last != null && clock.now().difference(_last!) < every - const Duration(milliseconds: 100)) return;
      _refresh();
    });
  }

  Future<void> _refresh() async {
    if (_busy || !mounted) return;
    _busy = true;
    _last = clock.now();
    try {
      final home = ref.read(homeProvider(widget.hubId)).value;
      final client = await ref.read(hubClientProvider(widget.hubId).future);
      for (final c in home?.cameras ?? const <Camera>[]) {
        if (!c.online || c.privacy) continue;
        try {
          final b = Uint8List.fromList(await client.snapshot(c.id, maxWidth: 480));
          if (!mounted) return;
          setState(() {
            _pictures[c.id] = b;
            _at[c.id] = clock.now();
          });
        } catch (_) {
          // Keep the last picture; the tile says how old it is.
        }
      }
    } catch (_) {
    } finally {
      _busy = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(homeProvider(widget.hubId));
    return Scaffold(
      appBar: AppBar(title: Text(l.gridTitle)),
      body: switch (home) {
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(homeProvider(widget.hubId))),
        AsyncData(:final value) => LayoutBuilder(builder: (context, box) {
            final cols = box.maxWidth > 700 ? 3 : (value.cameras.length <= 1 ? 1 : 2);
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(value.path == HubPath.local ? l.gridHintLocal : l.gridHintRemote, style: Theme.of(context).textTheme.bodyMedium),
              ),
              Expanded(
                child: GridView.count(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                  crossAxisCount: cols,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 16 / 11,
                  children: [
                    for (final c in value.cameras)
                      _GridTile(
                        key: Key('grid-${c.id}'),
                        camera: c,
                        picture: _pictures[c.id],
                        at: _at[c.id],
                        onTap: c.online && !c.privacy ? () => context.push('/live/${widget.hubId}/${c.id}') : null,
                      ),
                  ],
                ),
              ),
            ]);
          }),
        _ => const LoadingView(),
      },
    );
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({super.key, required this.camera, required this.picture, required this.at, required this.onTap});
  final Camera camera;
  final Uint8List? picture;
  final DateTime? at;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final note = camera.privacy ? l.privacyOffChip : (!camera.online ? l.cameraOffline : null);
    return Material(
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(12),
      color: Colors.black,
      child: InkWell(
        onTap: onTap,
        child: Stack(fit: StackFit.expand, children: [
          if (picture != null && note == null) Image.memory(picture!, fit: BoxFit.cover, gaplessPlayback: true, semanticLabel: camera.name),
          if (note != null || picture == null)
            Center(
              child: note == null
                  ? const CircularProgressIndicator()
                  : Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.videocam_off_outlined, color: scheme.surface),
                      Text(note, style: TextStyle(color: scheme.surface)),
                    ]),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
              decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black87, Colors.transparent])),
              child: Text(camera.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }
}
