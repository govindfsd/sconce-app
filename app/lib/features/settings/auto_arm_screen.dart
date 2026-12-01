// Arming by location (contract 7.12): the home-wide switch (admins) and this phone's part
// (anyone). Location permission is asked only here, after saying why.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';
import '../onboarding/onboarding_providers.dart';
import '../onboarding/setup_platform.dart';
import 'device_settings_screens.dart' show say;
import 'presence.dart';

final autoArmProvider = FutureProvider.autoDispose.family<AutoArm, String>((ref, hubId) async {
  final c = await ref.watch(hubClientProvider(hubId).future);
  return c.autoArm();
});

final thisPhoneTakesPartProvider = FutureProvider.autoDispose.family<bool, String>((ref, hubId) => ref.watch(presenceWatcherProvider).isOn(hubId));

class AutoArmScreen extends ConsumerWidget {
  const AutoArmScreen({super.key, required this.hubId});
  final String hubId;

  Future<void> _set(BuildContext context, WidgetRef ref, AutoArm a, {bool? enabled, bool? disarm}) async {
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      final c = await ref.read(hubClientProvider(hubId).future);
      await c.setAutoArm(enabled: enabled ?? a.enabled, disarmOnArrival: disarm ?? a.disarmOnArrival);
      app.invalidate(autoArmProvider(hubId));
    } catch (e) {
      if (context.mounted) say(context, errorMessage(AppLocalizations.of(context), e));
    }
  }

  Future<void> _thisPhone(BuildContext context, WidgetRef ref, bool on) async {
    final l = AppLocalizations.of(context);
    final watcher = ref.read(presenceWatcherProvider);
    try {
      if (!on) {
        await watcher.stop(hubId);
      } else {
        // Say why first, then the system's own questions.
        final go = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: Text(l.autoThisPhone),
            content: Text('${l.autoWhy}\n\n${l.autoAllowAlways}'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.commonCancel)),
              TextButton(key: const Key('location-continue'), onPressed: () => Navigator.pop(d, true), child: Text(l.commonContinue)),
            ],
          ),
        );
        if (go != true) return;
        final gate = ref.read(permissionGateProvider);
        if (await gate.request(AppPermission.location) != PermissionResult.granted ||
            await gate.request(AppPermission.locationAlways) != PermissionResult.granted) {
          if (context.mounted) say(context, l.autoDenied);
          return;
        }
        await watcher.start(hubId);
      }
      ref.invalidate(thisPhoneTakesPartProvider(hubId));
      ref.invalidate(autoArmProvider(hubId));
    } catch (e) {
      if (context.mounted) say(context, errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final st = ref.watch(autoArmProvider(hubId));
    final mine = ref.watch(thisPhoneTakesPartProvider(hubId)).value ?? false;
    final admin = ref.watch(homeProvider(hubId)).value?.canChangeMode ?? false;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.autoTitle)),
      body: switch (st) {
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(autoArmProvider(hubId))),
        AsyncData(value: final a) => ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            Text(l.autoIntro, style: t.bodyLarge),
            const SizedBox(height: 8),
            Text(l.autoPhones(a.phones), key: const Key('auto-phones'), style: t.titleSmall),
            SwitchListTile(
              key: const Key('auto-enabled'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.autoEnabled),
              subtitle: a.enabled ? Text(a.confirmationsLeft > 0 ? l.autoAsks(a.confirmationsLeft) : l.autoNoMoreAsks) : null,
              value: a.enabled,
              onChanged: admin ? (v) => _set(context, ref, a, enabled: v) : null,
            ),
            SwitchListTile(
              key: const Key('auto-disarm'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.autoDisarm),
              subtitle: Text(l.autoDisarmHint),
              value: a.disarmOnArrival,
              onChanged: admin && a.enabled ? (v) => _set(context, ref, a, disarm: v) : null,
            ),
            if (!admin) Text(l.autoAdminOnly, style: t.bodyMedium),
            const Divider(height: 32),
            SwitchListTile(
              key: const Key('auto-this-phone'),
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.location_on_outlined),
              title: Text(l.autoThisPhone),
              subtitle: Text(l.autoThisPhoneHint),
              value: mine,
              onChanged: (v) => _thisPhone(context, ref, v),
            ),
          ]),
        _ => const LoadingView(),
      },
    );
  }
}
