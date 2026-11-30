// Settings tab. Grows as features land: profile, people, hub, security and privacy come next.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/sign_out.dart';
import '../home/home_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.settingsSignOutTitle),
        content: Text(l.settingsSignOutBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
          TextButton(key: const Key('confirm-sign-out'), onPressed: () => Navigator.pop(c, true), child: Text(l.settingsSignOut)),
        ],
      ),
    );
    if (ok != true) return;
    await signOutHere(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hubs = ref.watch(myHubsProvider);
    final hubId = hubs.value?.firstOrNull?.hubId;
    final cameras = hubId == null ? null : ref.watch(homeProvider(hubId)).value?.cameras;
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: hubs.isLoading
          ? const LoadingView()
          : ListView(children: [
              ListTile(
                key: const Key('settings-profile'),
                leading: const Icon(Icons.person_outline),
                title: Text(l.settingsProfile),
                subtitle: Text(ref.watch(authUserProvider).value?.email ?? ''),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/profile'),
              ),
              if (hubId != null) ...[
                ListTile(
                  key: const Key('settings-notifications'),
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l.settingsNotifications),
                  subtitle: Text(l.settingsNotificationsSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/notifications/$hubId'),
                ),
                ListTile(
                  key: const Key('settings-people'),
                  leading: const Icon(Icons.group_outlined),
                  title: Text(l.settingsPeople),
                  subtitle: Text(l.settingsPeopleSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/people/$hubId'),
                ),
                ListTile(
                  key: const Key('settings-modes'),
                  leading: const Icon(Icons.tune),
                  title: Text(l.settingsModes),
                  subtitle: Text(l.settingsModesSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/modes/$hubId'),
                ),
                if (cameras != null && cameras.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                    child: Semantics(header: true, child: Text(l.settingsCameras, style: Theme.of(context).textTheme.titleSmall)),
                  ),
                  for (final c in cameras)
                    ListTile(
                      key: Key('settings-camera-${c.id}'),
                      leading: const Icon(Icons.videocam_outlined),
                      title: Text(c.name),
                      subtitle: Text(l.settingsCameraSub),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/settings/camera/$hubId/${c.id}'),
                    ),
                ],
                ListTile(
                  key: const Key('settings-hub'),
                  leading: const Icon(Icons.router_outlined),
                  title: Text(l.settingsHub),
                  subtitle: Text(l.settingsHubSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/hub/$hubId'),
                ),
              ],
              ListTile(
                key: const Key('settings-security'),
                leading: const Icon(Icons.lock_outline),
                title: Text(l.settingsSecurity),
                subtitle: Text(l.settingsSecuritySub),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/security'),
              ),
              ListTile(
                key: const Key('settings-privacy'),
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l.settingsPrivacy),
                subtitle: Text(l.settingsPrivacySub),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/privacy'),
              ),
              const Divider(height: 32),
              ListTile(
                key: const Key('sign-out'),
                leading: const Icon(Icons.logout),
                title: Text(l.settingsSignOut),
                onTap: () => _signOut(context, ref),
              ),
            ]),
    );
  }
}
