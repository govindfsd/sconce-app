import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import 'presence.dart' show presenceWatcherProvider;
import '../account/sign_out.dart' show stopPresence;
import '../../core/util/messages.dart';
import '../../data/auth/auth_service.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/auth_screens.dart' show FormErrorBanner;
import '../lock/app_lock.dart';

/// States the data kept, in plain words (India's DPDP Act and both app stores).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    Widget section(IconData icon, String head, List<String> lines) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(head, style: t.titleMedium),
                const SizedBox(height: 4),
                for (final s in lines) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(s, style: t.bodyLarge)),
              ]),
            ),
          ]),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.privacyTitle)),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        section(Icons.home_outlined, l.privacyRecordingsHead, [l.privacyRecordings]),
        section(Icons.inventory_2_outlined, l.privacyKeepHead, [l.privacyKeepAccount, l.privacyKeepHomes, l.privacyKeepPhones, l.privacyNoTracking]),
        const Divider(height: 32),
        ListTile(
          key: const Key('delete-account'),
          leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
          title: Text(l.privacyDelete, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          onTap: () => context.push('/settings/delete-account'),
        ),
      ]),
    );
  }
}

/// Real deletion: confirms the password, then the relay deletes the account and releases
/// owned hubs (which wipe their recordings), then the sign-in account and this phone's data go.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});
  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final auth = ref.read(authServiceProvider);
    final app = ref.app; // the clean-up carries on after the account is gone and this screen closes
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Password accounts type it; Google accounts confirm with Google. The relay needs a recent sign-in.
      await auth.reauthenticate(_password.text);
      await app.read(relayApiProvider).deleteAccount();
      await stopPresence(app.read(presenceWatcherProvider), app.read(myHubsProvider).value ?? const []);
      app.read(hubTokensProvider).clear();
      await app.read(appLockStoreProvider).clear();
      await app.read(secureStoreProvider).deleteAll();
      await auth.deleteUser();
      app.invalidate(appLockProvider);
    } on AuthError catch (e) {
      if (mounted) setState(() => _error = errorMessage(l, e));
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final usesPassword = ref.watch(authServiceProvider).usesPassword;
    return Scaffold(
      appBar: AppBar(title: Text(l.deleteTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        FormErrorBanner(l.deleteWarning),
        const SizedBox(height: 16),
        if (_error != null) ...[FormErrorBanner(_error!), const SizedBox(height: 16)],
        if (usesPassword) ...[
          Text(l.deleteConfirmPassword, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          TextField(key: const Key('delete-password'), controller: _password, obscureText: true, decoration: InputDecoration(labelText: l.authPassword)),
        ] else
          Text(l.deleteNeedsGoogle),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, foregroundColor: Theme.of(context).colorScheme.onError),
          onPressed: _busy ? null : _delete,
          child: Text(l.deleteButton),
        ),
      ]),
    );
  }
}
