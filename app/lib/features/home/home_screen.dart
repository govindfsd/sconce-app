import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/hub/hub_connection.dart';
import '../../data/models/models.dart' hide Clip;
import '../../l10n/gen/app_localizations.dart';
import '../sharing/people_screen.dart' show InviteCard;
import '../sharing/sharing_controller.dart';
import 'home_controller.dart';
import 'shortcuts.dart';
import '../events/event_text.dart' show eventWhat;

/// Picks the hub and shows its home. With no hub yet, offers to add one.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hubs = ref.watch(myHubsProvider);
    return hubs.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(body: ErrorView(error: e, onRetry: () => ref.invalidate(myHubsProvider))),
      data: (list) {
        final invites = ref.watch(myInvitesProvider).value ?? const [];
        if (list.isEmpty) {
          final empty = EmptyView(
            icon: Icons.router_outlined,
            title: l.homeEmptyTitle,
            body: l.homeEmptyBody,
            action: l.homeAddHub,
            onAction: () => context.push('/add-hub'),
          );
          return Scaffold(
            appBar: AppBar(title: Text(l.appName)),
            body: invites.isEmpty
                ? empty
                : ListView(padding: const EdgeInsets.all(16), children: [
                    // Invited family members see their invite first.
                    for (final inv in invites) Padding(padding: const EdgeInsets.only(bottom: 12), child: InviteCard(invite: inv)),
                    empty,
                  ]),
          );
        }
        return _HubHome(hubId: list.first.hubId, title: list.first.name);
      },
    );
  }
}

class _HubHome extends ConsumerWidget {
  const _HubHome({required this.hubId, required this.title});
  final String hubId, title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider(hubId));
    final l = AppLocalizations.of(context);
    // Keep the Android home-screen widget in step with the home's mode.
    ref.listen(homeProvider(hubId), (prev, next) {
      final v = next.value;
      if (v == null || prev?.value?.hub.mode == v.hub.mode && prev?.value?.hub.name == v.hub.name) return;
      unawaited(() async {
        DateTime? at;
        String? what;
        try {
          final c = await ref.read(hubClientProvider(hubId).future);
          final e = (await c.events(limit: 1)).items.firstOrNull;
          if (e != null) {
            at = e.startedAt;
            what = eventWhat(l, e.type, e.labels);
          }
        } catch (_) {}
        await syncHomeWidget(home: v.hub.name, mode: v.hub.mode, modeLabel: modeName(l, v.hub.mode), lastAt: at, lastText: what, l: l);
      }());
    });
    return Scaffold(
      appBar: AppBar(title: Text(title.isEmpty ? AppLocalizations.of(context).homeTitle : title)),
      body: switch (home) {
        AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.refresh(homeProvider(hubId).future),
            child: HomeView(
              state: value,
              snapshot: (cam) => ref.watch(snapshotProvider((hubId, cam.id, cam.lastSnapshotAt))).value,
              onMode: (m) => _setMode(context, ref, m),
              onCamera: (cam) => context.push('/live/$hubId/${cam.id}'),
              onAddCamera: () => context.push('/add-camera/$hubId'),
              onHubStatus: () => context.push('/hub-status/$hubId'),
              onGrid: () => context.push('/grid/$hubId'),
              header: [for (final inv in ref.watch(myInvitesProvider).value ?? const <Invite>[]) InviteCard(invite: inv)],
            ),
          ),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(homeProvider(hubId))),
        _ => const LoadingView(),
      },
    );
  }

  Future<void> _setMode(BuildContext context, WidgetRef ref, String mode) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(homeProvider(hubId).notifier).setMode(mode);
      if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(l.modeChanged(modeName(l, mode)))));
    } catch (e) {
      if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    }
  }
}

String modeName(AppLocalizations l, String mode) => switch (mode) {
      'away' => l.modeAway,
      'night' => l.modeNight,
      _ => l.modeHome,
    };

/// The home screen body, free of providers so it can be tested on its own.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.state,
    required this.snapshot,
    required this.onMode,
    required this.onCamera,
    required this.onAddCamera,
    this.header = const [],
    this.onHubStatus,
    this.onGrid,
  });

  /// "See all cameras" (shown with two or more).
  final VoidCallback? onGrid;

  final VoidCallback? onHubStatus;

  /// Shown above everything else (invites to other homes).
  final List<Widget> header;

  final HomeState state;
  final Uint8List? Function(Camera) snapshot;
  final ValueChanged<String> onMode;
  final ValueChanged<Camera> onCamera;
  final VoidCallback onAddCamera;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final canAdd = state.canChangeMode && state.cameras.length < state.hub.limits.maxCameras;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        for (final h in header) Padding(padding: const EdgeInsets.only(bottom: 12), child: h),
        ModeSelector(mode: state.hub.mode, enabled: state.canChangeMode, onChanged: onMode),
        const SizedBox(height: 16),
        if (state.cameras.length >= 2 && onGrid != null) ...[
          FilledButton.tonalIcon(key: const Key('open-grid'), onPressed: onGrid, icon: const Icon(Icons.grid_view), label: Text(l.gridOpen)),
          const SizedBox(height: 12),
        ],
        if (state.cameras.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: EmptyView(
                icon: Icons.videocam_outlined,
                title: l.homeNoCamerasTitle,
                body: l.homeNoCamerasBody,
                action: state.canChangeMode ? l.homeAddCamera : null,
                onAction: onAddCamera,
              ),
            ),
          )
        else
          for (final cam in state.cameras) ...[
            CameraTile(camera: cam, image: snapshot(cam), onTap: () => onCamera(cam)),
            const SizedBox(height: 12),
          ],
        if (state.cameras.isNotEmpty && canAdd)
          OutlinedButton.icon(onPressed: onAddCamera, icon: const Icon(Icons.add), label: Text(l.homeAddCamera)),
        const SizedBox(height: 16),
        InkWell(
          key: const Key('hub-card'),
          borderRadius: BorderRadius.circular(16),
          onTap: onHubStatus,
          child: HubStatusCard(hub: state.hub, path: state.path),
        ),
      ],
    );
  }
}

class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key, required this.mode, required this.enabled, required this.onChanged});
  final String mode;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hint = switch (mode) { 'away' => l.modeAwayHint, 'night' => l.modeNightHint, _ => l.modeHomeHint };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SegmentedButton<String>(
        key: const Key('mode-selector'),
        segments: [
          ButtonSegment(value: 'home', label: Text(l.modeHome), icon: const Icon(Icons.home_outlined)),
          ButtonSegment(value: 'away', label: Text(l.modeAway), icon: const Icon(Icons.directions_walk)),
          ButtonSegment(value: 'night', label: Text(l.modeNight), icon: const Icon(Icons.bedtime_outlined)),
        ],
        selected: {mode},
        showSelectedIcon: false,
        style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size.fromHeight(56))),
        onSelectionChanged: enabled ? (s) => onChanged(s.first) : null,
      ),
      const SizedBox(height: 6),
      Text(hint, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
    ]);
  }
}

class CameraTile extends StatelessWidget {
  const CameraTile({super.key, required this.camera, required this.image, required this.onTap});
  final Camera camera;
  final Uint8List? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.status;
    final setupDone = camera.setupState == 'online' || camera.online;
    final status = camera.privacy ? l.privacyTurnedOff : (!setupDone ? l.cameraConnecting : (camera.online ? l.cameraOnline : l.cameraOffline));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // A camera that is off opens its live screen, which says so and offers to turn it on.
        onTap: camera.online || camera.privacy ? onTap : null,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(fit: StackFit.expand, children: [
              if (camera.privacy)
                ColoredBox(
                  color: Theme.of(context).colorScheme.inverseSurface,
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.videocam_off_outlined, size: 44, color: Theme.of(context).colorScheme.onInverseSurface),
                      const SizedBox(height: 6),
                      Text(l.privacyOffChip, style: TextStyle(color: Theme.of(context).colorScheme.onInverseSurface)),
                    ]),
                  ),
                )
              else if (image != null && camera.online)
                Image.memory(image!, fit: BoxFit.cover, gaplessPlayback: true, semanticLabel: camera.name)
              else
                ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Icon(camera.online ? Icons.videocam_outlined : Icons.videocam_off_outlined, size: 48, color: s.offline),
                ),
              if (camera.nightVision)
                Positioned(left: 8, top: 8, child: _Chip(icon: Icons.nightlight_round, label: l.cameraNightVision)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(camera.name, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    Icon(Icons.circle, size: 10, color: camera.online && !camera.privacy ? s.armed : s.offline),
                    const SizedBox(width: 6),
                    Flexible(child: Text(status, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: camera.armed ? l.cameraArmed : l.cameraNotArmed,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(camera.armed ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                      color: camera.armed ? s.armed : s.offline),
                  const SizedBox(width: 4),
                  ExcludeSemantics(child: Text(camera.armed ? l.cameraArmed : l.cameraNotArmed)),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ]),
      );
}

class HubStatusCard extends StatelessWidget {
  const HubStatusCard({super.key, required this.hub, required this.path});
  final Hub hub;
  final HubPath? path;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.status;
    final storagePct = hub.storage.totalBytes == 0 ? 0 : (hub.storage.usedBytes * 100 / hub.storage.totalBytes).round();
    final internet = switch (hub.internet.path) {
      'sim' => (l.hubInternetSim, Icons.signal_cellular_alt, s.warning),
      'none' => (l.hubInternetNone, Icons.signal_wifi_off, Theme.of(context).colorScheme.error),
      _ => (l.hubInternetBroadband, Icons.wifi, s.armed),
    };
    final onBattery = hub.power.source == 'battery';
    final rows = <(IconData, String, Color)>[
      (internet.$2, internet.$1, internet.$3),
      if (hub.internet.sim.present && hub.internet.sim.signal != null)
        (Icons.sim_card_outlined, l.hubSimSignal(hub.internet.sim.signal!), Theme.of(context).colorScheme.onSurfaceVariant),
      (
        onBattery ? Icons.battery_alert_outlined : Icons.power_outlined,
        onBattery
            ? (hub.power.minutesLeft != null ? l.hubPowerBatteryLeft(hub.power.minutesLeft!) : l.hubPowerBattery)
            : l.hubPowerMains,
        onBattery ? s.warning : s.armed,
      ),
      (Icons.sd_storage_outlined, l.hubStorageUsed(storagePct), storagePct >= 90 ? s.warning : Theme.of(context).colorScheme.onSurfaceVariant),
      if (path != null)
        (path == HubPath.local ? Icons.home_outlined : Icons.public, path == HubPath.local ? l.pathLocal : l.pathRemote,
            Theme.of(context).colorScheme.onSurfaceVariant),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.hubStatusTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [Icon(r.$1, color: r.$3), const SizedBox(width: 12), Expanded(child: Text(r.$2))]),
            ),
        ]),
      ),
    );
  }
}
