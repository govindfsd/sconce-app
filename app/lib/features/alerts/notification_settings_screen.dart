import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../notifications/fcm_push.dart' show criticalAlertsProvider;
import '../events/event_text.dart' show labelText;
import 'alert_widgets.dart';
import 'alerts_controller.dart';

String notificationTypeText(AppLocalizations l, String t) => switch (t) {
      'motion' => l.notifMotion,
      'person' => l.notifPerson,
      'tamper' => l.notifTamper,
      'camera_offline' => l.notifCameraOffline,
      'camera_battery_low' => l.notifCameraBattery,
      'hub_on_battery' => l.notifHubBattery,
      'hub_internet_lost' => l.notifHubInternet,
      'storage_low' => l.notifStorage,
      'sim_data_high' => l.notifSimData,
      'everyone_left' => l.notifEveryoneLeft,
      'auto_mode' => l.notifAutoMode,
      _ => t,
    };

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = notificationsProvider(hubId);
    final s = ref.watch(p);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifTitle)),
      body: switch (s) {
        AsyncData(:final value) => _Body(state: value, controller: ref.read(p.notifier)),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(p)),
        _ => const LoadingView(),
      },
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state, required this.controller});
  final NotificationsState state;
  final NotificationsController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final prefs = state.prefs;
    final q = prefs.quietHours;
    final types = notificationTypes.where((t) => t != 'person' || state.personDetection);
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(l.notifIntro, style: Theme.of(context).textTheme.bodyLarge)),
      for (final t in types)
        SwitchListTile(
          key: Key('type-$t'),
          title: Text(notificationTypeText(l, t)),
          value: prefs.types[t] ?? true,
          onChanged: (v) => saveOrSay(context, () => controller.setType(t, v)),
        ),
      if (state.labels.isNotEmpty) ...[
        const Divider(height: 32),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: Text(l.notifLabelsTitle, style: Theme.of(context).textTheme.titleMedium)),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: Text(l.notifLabelsHint, style: Theme.of(context).textTheme.bodyMedium)),
        for (final lab in state.labels)
          SwitchListTile(
            key: Key('label-$lab'),
            title: Text(labelText(l, lab)),
            subtitle: lab == 'animal' ? Text(l.notifLabelAnimalHint) : null,
            value: prefs.labels[lab] ?? true,
            onChanged: prefs.types['motion'] == false ? null : (v) => saveOrSay(context, () => controller.setLabel(lab, v)),
          ),
      ],
      if (ref.watch(criticalAlertsProvider) != null) ...[
        const Divider(height: 32),
        SwitchListTile(
          key: const Key('critical'),
          secondary: const Icon(Icons.notification_important_outlined),
          title: Text(l.criticalTitle),
          subtitle: Text(l.criticalHint),
          value: prefs.critical,
          onChanged: (v) => saveOrSay(context, () async {
            // iOS asks the person for critical-alert permission the first time.
            if (v && !await ref.read(criticalAlertsProvider)!()) return;
            await controller.setCritical(v);
          }),
        ),
      ],
      const Divider(height: 32),
      SwitchListTile(
        key: const Key('quiet-hours'),
        title: Text(l.notifQuietHours),
        subtitle: Text(l.notifQuietHoursSub),
        value: q.enabled,
        onChanged: (v) => saveOrSay(context, () => controller.setQuietHours(q.copyWith(enabled: v))),
      ),
      if (q.enabled) ...[
        ListTile(
          key: const Key('quiet-from'),
          title: Text(l.notifQuietFrom),
          trailing: Text(clockText(context, q.start), style: Theme.of(context).textTheme.titleMedium),
          onTap: () async {
            final v = await pickClock(context, q.start);
            if (v != null && context.mounted) await saveOrSay(context, () => controller.setQuietHours(q.copyWith(start: v)));
          },
        ),
        ListTile(
          key: const Key('quiet-to'),
          title: Text(l.notifQuietTo),
          trailing: Text(clockText(context, q.end), style: Theme.of(context).textTheme.titleMedium),
          onTap: () async {
            final v = await pickClock(context, q.end);
            if (v != null && context.mounted) await saveOrSay(context, () => controller.setQuietHours(q.copyWith(end: v)));
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(l.notifQuietStillAlerts)),
          ]),
        ),
      ],
    ]);
  }
}
