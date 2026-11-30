import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/auth/auth_service.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/auth_screens.dart' show FormErrorBanner;
import '../account/sign_out.dart';
import '../lock/app_lock.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  Future<bool> _confirm(BuildContext context, String title, String body, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppLocalizations.of(c).commonCancel)),
            TextButton(key: const Key('confirm'), onPressed: () => Navigator.pop(c, true), child: Text(action)),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lock = ref.watch(appLockProvider);
    final auth = ref.watch(authServiceProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.securityTitle)),
      body: switch (lock) {
        AsyncData(:final value) => ListView(children: [
            SwitchListTile(
              key: const Key('lock-switch'),
              title: Text(l.securityLock),
              subtitle: Text(l.securityLockSub),
              value: value.settings.enabled,
              onChanged: (on) async {
                if (on) {
                  await context.push('/lock-setup');
                } else {
                  await ref.read(appLockStoreProvider).disable();
                  await ref.read(appLockProvider.notifier).reload(locked: false);
                }
              },
            ),
            if (value.settings.enabled) ...[
              FutureBuilder<bool>(
                future: ref.read(biometricsProvider).available(),
                builder: (context, snap) => snap.data != true
                    ? const SizedBox.shrink()
                    : SwitchListTile(
                        key: const Key('bio-switch'),
                        title: Text(l.securityBio),
                        value: value.settings.biometrics,
                        onChanged: (on) async {
                          if (on && !await ref.read(biometricsProvider).authenticate(l.lockReason)) return;
                          await ref.read(appLockStoreProvider).setBiometrics(on);
                          await ref.read(appLockProvider.notifier).reload();
                        },
                      ),
              ),
              ListTile(key: const Key('change-pin'), title: Text(l.securityChangePin), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/settings/security/pin')),
            ],
            const Divider(height: 24),
            if (auth.usesPassword)
              ListTile(
                key: const Key('change-password'),
                title: Text(l.securityChangePassword),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/security/password'),
              ),
            ListTile(
              key: const Key('sign-out-all'),
              title: Text(l.securitySignOutAll),
              subtitle: Text(l.securitySignOutAllSub),
              onTap: () async {
                if (!await _confirm(context, l.securitySignOutAllTitle, l.securitySignOutAllBody, l.securitySignOutAll)) return;
                try {
                  await ref.read(relayApiProvider).signOutEverywhere();
                  await signOutHere(ref);
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
                }
              },
            ),
          ]),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(appLockProvider)),
        _ => const LoadingView(),
      },
    );
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController(), _next = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).changePassword(current: _current.text, next: _next.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.securityPasswordChanged)));
      context.pop();
    } on AuthError catch (e) {
      setState(() => _error = errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.securityChangePassword)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (_error != null) ...[FormErrorBanner(_error!), const SizedBox(height: 16)],
        TextField(key: const Key('current-password'), controller: _current, obscureText: true, decoration: InputDecoration(labelText: l.securityCurrentPassword)),
        const SizedBox(height: 16),
        TextField(
          key: const Key('new-password'),
          controller: _next,
          obscureText: true,
          decoration: InputDecoration(labelText: l.securityNewPassword, helperText: l.authPasswordHint),
        ),
        const SizedBox(height: 24),
        FilledButton(key: const Key('save-password'), onPressed: _busy ? null : _save, child: Text(l.commonSave)),
      ]),
    );
  }
}
