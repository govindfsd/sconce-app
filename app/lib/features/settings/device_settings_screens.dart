// Camera settings, hub settings and hub status.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/util/messages.dart';
import '../../core/util/units.dart';
import '../../core/widgets/state_views.dart';
import '../../data/hub/hub_connection.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../events/storage_screen.dart' show StorageView;
import '../home/home_controller.dart';
import 'updates_screen.dart';

Future<bool> confirmDialog(BuildContext context, String title, String body, String action, {bool danger = true}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppLocalizations.of(c).commonCancel)),
          TextButton(
            key: const Key('confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(action, style: danger ? TextStyle(color: Theme.of(c).colorScheme.error) : null),
          ),
        ],
      ),
    ) ??
    false;

void say(BuildContext context, String t) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(t)));

// ---------------------------------------------------------------------------
// Camera

/// Privacy mode on or off (owner and admins). The hub ends live views at once when it goes off.
Future<bool> setCameraPrivacy(BuildContext context, WidgetRef ref, String hubId, Camera cam, {required bool privacy}) async {
  final l = AppLocalizations.of(context);
  final app = ref.app; // refresh even if this screen closes meanwhile
  try {
    final client = await ref.read(hubClientProvider(hubId).future);
    await client.updateCamera(cam.id, privacy: privacy);
    app.invalidate(homeProvider(hubId));
    if (context.mounted) say(context, privacy ? l.privacyTurnedOffSaid(cam.name) : l.privacyTurnedOnSaid(cam.name));
    return true;
  } catch (e) {
    if (context.mounted) say(context, errorMessage(l, e));
    return false;
  }
}

class CameraSettingsScreen extends ConsumerWidget {
  const CameraSettingsScreen({super.key, required this.hubId, required this.cameraId});
  final String hubId, cameraId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(homeProvider(hubId));
    final cam = home.value?.cameras.where((c) => c.id == cameraId).firstOrNull;
    final canEdit = home.value?.canChangeMode ?? false;
    if (home.hasError) return Scaffold(appBar: AppBar(), body: ErrorView(error: home.error!, onRetry: () => ref.invalidate(homeProvider(hubId))));
    if (cam == null) return Scaffold(appBar: AppBar(), body: const LoadingView());
    final signal = switch (cam.wifi.quality) { 'good' => l.camSignalGood, 'fair' => l.camSignalFair, _ => l.camSignalPoor };
    return Scaffold(
      appBar: AppBar(title: Text(l.camSettingsTitle(cam.name))),
      body: ListView(children: [
        if (canEdit)
          SwitchListTile(
            key: const Key('cam-privacy'),
            secondary: Icon(cam.privacy ? Icons.videocam_off_outlined : Icons.videocam_outlined),
            title: Text(l.privacyCameraOn),
            subtitle: Text(cam.privacy ? l.privacyCameraOffBody : l.privacyCameraOnBody),
            value: !cam.privacy,
            onChanged: (on) => setCameraPrivacy(context, ref, hubId, cam, privacy: !on),
          )
        else if (cam.privacy)
          ListTile(leading: const Icon(Icons.videocam_off_outlined), title: Text(l.privacyTurnedOff), subtitle: Text(l.privacyAskAdmin)),
        if (canEdit)
          ListTile(
            key: const Key('cam-rename'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(l.camSettingsNamePlace),
            subtitle: Text(cam.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _rename(context, ref, cam),
          ),
        ListTile(
          key: const Key('cam-alerts'),
          leading: const Icon(Icons.notifications_outlined),
          title: Text(l.camSettingsAlerts),
          subtitle: Text(cam.armed ? l.cameraArmed : l.cameraNotArmed),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/camera/$hubId/$cameraId/alerts'),
        ),
        ListTile(leading: const Icon(Icons.wifi), title: Text(l.camSettingsSignal), subtitle: Text(cam.online ? signal : l.cameraOffline)),
        ListTile(
          leading: Icon(cam.battery.onBattery ? Icons.battery_alert_outlined : Icons.power_outlined),
          title: Text(l.camSettingsPower),
          subtitle: Text(cam.battery.onBattery ? l.camPowerBattery(cam.battery.percent) : l.camPowerMains(cam.battery.percent)),
        ),
        ListTile(leading: const Icon(Icons.memory), title: Text(l.camSettingsFirmware), subtitle: Text(cam.firmware.isEmpty ? '–' : cam.firmware)),
        if (canEdit) ...[
          const Divider(height: 24),
          ListTile(
            key: const Key('cam-remove'),
            leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
            title: Text(l.camSettingsRemove, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () async {
              if (!await confirmDialog(context, l.camRemoveTitle(cam.name), l.camRemoveBody, l.camSettingsRemove)) return;
              final app = ref.app; // refresh even if this screen closes meanwhile
              try {
                final client = await ref.read(hubClientProvider(hubId).future);
                await client.removeCamera(cameraId);
                app.invalidate(homeProvider(hubId));
                if (!context.mounted) return;
                say(context, l.camRemoved(cam.name));
                context.pop();
              } catch (e) {
                if (context.mounted) say(context, errorMessage(l, e));
              }
            },
          ),
        ],
      ]),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Camera cam) async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController(text: cam.name);
    var place = cam.place;
    final saved = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(l.camSettingsNamePlace),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in [('front_door', l.camPlaceFront), ('gate', l.camPlaceGate), ('garden', l.camPlaceGarden), ('custom', l.camPlaceOther)])
                ChoiceChip(label: Text(p.$2), selected: place == p.$1, onSelected: (_) => set(() => place = p.$1)),
            ]),
            const SizedBox(height: 12),
            TextField(key: const Key('cam-name'), controller: name, decoration: InputDecoration(labelText: l.camName)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
            TextButton(key: const Key('cam-save'), onPressed: () => Navigator.pop(c, true), child: Text(l.camRename)),
          ],
        ),
      ),
    );
    if (saved != true || name.text.trim().isEmpty) return;
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      final client = await ref.read(hubClientProvider(hubId).future);
      await client.updateCamera(cam.id, name: name.text.trim(), place: place, placeLabel: place == 'custom' ? name.text.trim() : null);
      app.invalidate(homeProvider(hubId));
    } catch (e) {
      if (context.mounted) say(context, errorMessage(l, e));
    }
  }
}

// ---------------------------------------------------------------------------
// Hub

class HubSettingsScreen extends ConsumerStatefulWidget {
  const HubSettingsScreen({super.key, required this.hubId});
  final String hubId;
  @override
  ConsumerState<HubSettingsScreen> createState() => _HubSettingsScreenState();
}

class _HubSettingsScreenState extends ConsumerState<HubSettingsScreen> {
  bool? _offline;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(myHubsProvider).value?.where((h) => h.hubId == widget.hubId).firstOrNull;
    if (me == null) return Scaffold(appBar: AppBar(title: Text(l.hubSettingsTitle)), body: const LoadingView());
    final owner = me.role == 'owner', admin = owner || me.role == 'admin';
    final offline = _offline ?? me.notifyHubOffline;
    return Scaffold(
      appBar: AppBar(title: Text(l.hubSettingsTitle)),
      body: ListView(children: [
        ListTile(
          key: const Key('hub-name'),
          leading: const Icon(Icons.home_outlined),
          title: Text(l.hubSettingsName),
          subtitle: Text(me.name),
          trailing: admin ? const Icon(Icons.edit_outlined) : null,
          onTap: admin ? () => _rename(context, me.name) : null,
        ),
        if (admin)
          ListTile(
            key: const Key('hub-activity'),
            leading: const Icon(Icons.history),
            title: Text(l.activityTitle),
            subtitle: Text(l.activityTileHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/activity/${widget.hubId}'),
          ),
        ListTile(
          key: const Key('hub-updates'),
          leading: const Icon(Icons.system_update_outlined),
          title: Text(l.updTitle),
          subtitle: Text(switch (ref.watch(updatesProvider(widget.hubId)).value) {
            Updates(running: true) => l.updInstalling,
            Updates(anyAvailable: true) => l.updTileAvailable,
            Updates() => l.updTileCurrent,
            null => '',
          }),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/updates/${widget.hubId}'),
        ),
        ListTile(
          key: const Key('hub-backup'),
          leading: const Icon(Icons.cloud_outlined),
          title: Text(l.backupTitle),
          subtitle: Text(l.backupTileHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/backup/${widget.hubId}'),
        ),
        ListTile(
          key: const Key('hub-auto-arm'),
          leading: const Icon(Icons.location_on_outlined),
          title: Text(l.autoTitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/auto-arm/${widget.hubId}'),
        ),
        if (admin)
          ListTile(
            key: const Key('hub-sms'),
            leading: const Icon(Icons.sms_outlined),
            title: Text(l.smsTitle),
            subtitle: Text(l.smsTileHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/sms/${widget.hubId}'),
          ),
        ListTile(
          key: const Key('hub-messages'),
          leading: const Icon(Icons.record_voice_over_outlined),
          title: Text(l.messagesTitle),
          subtitle: Text(l.messagesTileHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/messages/${widget.hubId}'),
        ),
        ListTile(
          key: const Key('hub-status'),
          leading: const Icon(Icons.router_outlined),
          title: Text(l.hubSettingsStatus),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/hub-status/${widget.hubId}'),
        ),
        SwitchListTile(
          key: const Key('hub-offline-alerts'),
          secondary: const Icon(Icons.cloud_off_outlined),
          title: Text(l.hubSettingsOffline),
          subtitle: Text(l.hubSettingsOfflineSub),
          value: offline,
          onChanged: (v) async {
            setState(() => _offline = v);
            final app = ref.app; // refresh even if this screen closes meanwhile
            try {
              await ref.read(relayApiProvider).setNotifyHubOffline(widget.hubId, v);
              app.invalidate(myHubsProvider);
            } catch (e) {
              setState(() => _offline = !v);
              if (context.mounted) say(context, l.settingsSaveFailed);
            }
          },
        ),
        if (owner) ...[
          const Divider(height: 24),
          Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: Text(l.hubSettingsReset)),
          ListTile(
            key: const Key('hub-release'),
            leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
            title: Text(l.hubSettingsRelease, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () async {
              if (!await confirmDialog(context, l.hubReleaseTitle(me.name), l.hubReleaseBody, l.hubReleaseConfirm)) return;
              final app = ref.app; // refresh even if this screen closes meanwhile
              try {
                await ref.read(relayApiProvider).releaseHub(widget.hubId);
                await ref.read(pinStoreProvider).clear(widget.hubId);
                app.invalidate(myHubsProvider);
                if (!context.mounted) return;
                say(context, l.hubReleased);
                context.go('/home');
              } catch (e) {
                if (context.mounted) say(context, errorMessage(l, e));
              }
            },
          ),
        ],
      ]),
    );
  }

  Future<void> _rename(BuildContext context, String current) async {
    final l = AppLocalizations.of(context);
    final c = TextEditingController(text: current);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.hubSettingsName),
        content: TextField(key: const Key('hub-name-field'), controller: c, autofocus: true, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.commonCancel)),
          TextButton(key: const Key('hub-name-save'), onPressed: () => Navigator.pop(d, true), child: Text(l.commonSave)),
        ],
      ),
    );
    final name = c.text.trim();
    if (ok != true || name.isEmpty || name == current) return;
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      await ref.read(relayApiProvider).renameHub(widget.hubId, name);
      final client = await ref.read(hubClientProvider(widget.hubId).future);
      await client.rename(name);
      app.invalidate(myHubsProvider);
      if (context.mounted) say(context, l.hubSettingsNameSaved);
    } catch (e) {
      if (context.mounted) say(context, errorMessage(l, e));
    }
  }
}

final hubStatusStorageProvider = FutureProvider.autoDispose.family<Storage, String>((ref, hubId) async {
  final c = await ref.watch(hubClientProvider(hubId).future);
  return c.storage();
});

class HubStatusScreen extends ConsumerWidget {
  const HubStatusScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(homeProvider(hubId));
    return Scaffold(
      appBar: AppBar(title: Text(l.hubStatusTitle2)),
      body: switch (home) {
        AsyncData(:final value) => _status(context, ref, l, value),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(homeProvider(hubId))),
        _ => const LoadingView(),
      },
    );
  }

  Widget _status(BuildContext context, WidgetRef ref, AppLocalizations l, HomeState s) {
    final h = s.hub;
    final sim = h.internet.sim;
    final rows = <(IconData, String, String, Color?)>[
      (
        Icons.public,
        l.hubStatusInternet,
        switch (h.internet.path) { 'sim' => l.hubInternetSim, 'none' => l.hubInternetNone, _ => l.hubInternetBroadband },
        h.internet.path == 'broadband' ? null : context.status.warning,
      ),
      (Icons.sim_card_outlined, l.hubStatusSim, sim.present && sim.signal != null ? l.hubStatusSimValue(sim.operator ?? '', sim.signal!) : l.hubStatusNoSim, null),
      (
        Icons.power_outlined,
        l.hubStatusPower,
        h.power.source == 'battery'
            ? (h.power.minutesLeft != null ? l.hubPowerBatteryLeft(h.power.minutesLeft!) : l.hubPowerBattery)
            : l.hubPowerMains,
        h.power.source == 'battery' ? context.status.warning : null,
      ),
      (Icons.battery_full, l.hubStatusBackup, '${h.power.batteryPercent}%', null),
      (Icons.videocam_outlined, l.hubStatusCameras, '${s.cameras.where((c) => c.online).length} / ${s.cameras.length}', null),
      if (s.path != null) (Icons.phone_android, l.hubStatusConnection, s.path == HubPath.local ? l.pathLocal : l.pathRemote, null),
      (Icons.memory, l.hubStatusFirmware, h.firmware.isEmpty ? '–' : h.firmware, null),
    ];
    final storage = ref.watch(hubStatusStorageProvider(hubId)).value;
    return ListView(children: [
      if (sim.present)
        ListTile(
          key: const Key('sim-data'),
          leading: const Icon(Icons.data_usage),
          title: Text(l.hubStatusData),
          subtitle: Text(l.hubStatusDataValue(dataSize(sim.dataUsedThisMonthBytes))),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/sim/$hubId'),
        ),
      for (final r in rows)
        ListTile(
          leading: Icon(r.$1, color: r.$4),
          title: Text(r.$2),
          trailing: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 200), child: Text(r.$3, textAlign: TextAlign.end, style: TextStyle(color: r.$4))),
        ),
      if (storage != null) ...[
        const Divider(height: 24),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 0), child: Text(l.hubStatusStorage, style: Theme.of(context).textTheme.titleMedium)),
        SizedBox(height: 520, child: StorageView(storage: storage)),
      ],
    ]);
  }
}
