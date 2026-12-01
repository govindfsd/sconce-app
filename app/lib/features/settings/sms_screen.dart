// SMS fallback (contract 7.11): which numbers the hub texts when notifications cannot get
// through, with the cost cap and privacy said plainly, and a test button. Owner only to change.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';
import 'device_settings_screens.dart' show say;
import 'profile_screen.dart' show normalisePhone, profileProvider;

final smsProvider = FutureProvider.autoDispose.family<SmsSettings, String>((ref, hubId) async {
  final c = await ref.watch(hubClientProvider(hubId).future);
  return c.sms();
});

class SmsScreen extends ConsumerWidget {
  const SmsScreen({super.key, required this.hubId});
  final String hubId;

  Future<void> _save(BuildContext context, WidgetRef ref, SmsSettings s, {bool? enabled, List<SmsNumber>? numbers}) async {
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      final c = await ref.read(hubClientProvider(hubId).future);
      await c.setSms(enabled: enabled ?? s.enabled, numbers: numbers ?? s.numbers);
      app.invalidate(smsProvider(hubId));
    } catch (e) {
      if (context.mounted) say(context, errorMessage(AppLocalizations.of(context), e));
    }
  }

  Future<void> _addOther(BuildContext context, WidgetRef ref, SmsSettings s) async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController(), phone = TextEditingController();
    String? error;
    final n = await showDialog<SmsNumber>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(l.smsAddOther),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(key: const Key('sms-name'), controller: name, decoration: InputDecoration(labelText: l.smsNameLabel)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('sms-phone'),
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l.smsPhoneLabel, errorText: error),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text(l.commonCancel)),
            TextButton(
              key: const Key('sms-add-save'),
              onPressed: () {
                final p = normalisePhone(phone.text);
                if (p == null || p.isEmpty) return set(() => error = l.smsBadPhone);
                Navigator.pop(d, SmsNumber(name: _short(name.text.trim()), phone: p));
              },
              child: Text(l.commonSave),
            ),
          ],
        ),
      ),
    );
    if (n != null && context.mounted) await _save(context, ref, s, numbers: [...s.numbers, n]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final st = ref.watch(smsProvider(hubId));
    final owner = ref.watch(homeProvider(hubId)).value?.role == 'owner';
    return Scaffold(
      appBar: AppBar(title: Text(l.smsTitle)),
      body: switch (st) {
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(smsProvider(hubId))),
        AsyncData(:final value) => _body(context, ref, l, value, owner),
        _ => const LoadingView(),
      },
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, AppLocalizations l, SmsSettings s, bool owner) {
    final t = Theme.of(context).textTheme;
    final me = owner ? ref.watch(profileProvider).value : null;
    final have = s.numbers.map((n) => n.phone).toSet();
    final mine = me?.phone ?? '';
    final em = me?.emergencyContact;
    final full = s.numbers.length >= 3;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Text(l.smsIntro, style: t.bodyLarge),
      const SizedBox(height: 8),
      SwitchListTile(
        key: const Key('sms-enabled'),
        contentPadding: EdgeInsets.zero,
        title: Text(l.smsEnabled),
        value: s.enabled,
        onChanged: owner ? (v) => _save(context, ref, s, enabled: v) : null,
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.payments_outlined), const SizedBox(width: 8), Expanded(child: Text(l.smsCost(s.dailyCap)))]),
            const SizedBox(height: 8),
            Row(children: [const Icon(Icons.lock_open_outlined), const SizedBox(width: 8), Expanded(child: Text(l.smsPrivacy))]),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      Text(l.smsNumbers, style: t.titleMedium),
      for (final n in s.numbers)
        ListTile(
          key: Key('sms-number-${n.phone}'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.sms_outlined),
          title: Text(n.name.isEmpty ? n.phone : n.name),
          subtitle: n.name.isEmpty ? null : Text(n.phone),
          trailing: owner
              ? IconButton(
                  tooltip: l.commonDelete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _save(context, ref, s, numbers: s.numbers.where((x) => x.phone != n.phone).toList()),
                )
              : null,
        ),
      if (!owner)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.smsOwnerOnly, style: t.bodyMedium))
      else if (full)
        Text(l.smsMax, style: t.bodyMedium)
      else ...[
        if (mine.isNotEmpty && !have.contains(mine))
          TextButton.icon(
            key: const Key('sms-add-mine'),
            onPressed: () => _save(context, ref, s, numbers: [...s.numbers, SmsNumber(name: _short(me!.displayName), phone: mine)]),
            icon: const Icon(Icons.add),
            label: Text(l.smsAddMine(mine)),
          ),
        if (em != null && em.phone.isNotEmpty && !have.contains(em.phone))
          TextButton.icon(
            key: const Key('sms-add-emergency'),
            onPressed: () => _save(context, ref, s, numbers: [...s.numbers, SmsNumber(name: _short(em.name), phone: em.phone)]),
            icon: const Icon(Icons.add),
            label: Text(l.smsAddEmergency(em.name, em.phone)),
          ),
        TextButton.icon(key: const Key('sms-add-other'), onPressed: () => _addOther(context, ref, s), icon: const Icon(Icons.add), label: Text(l.smsAddOther)),
      ],
      const SizedBox(height: 16),
      if (owner)
        OutlinedButton.icon(
          key: const Key('sms-test'),
          onPressed: s.numbers.isEmpty
              ? null
              : () async {
                  try {
                    final c = await ref.read(hubClientProvider(hubId).future);
                    final n = await c.testSms();
                    ref.invalidate(smsProvider(hubId));
                    if (context.mounted) say(context, l.smsTestSent(n));
                  } catch (e) {
                    if (context.mounted) say(context, errorMessage(l, e));
                  }
                },
          icon: const Icon(Icons.send_outlined),
          label: Text(l.smsTest),
        ),
      const SizedBox(height: 8),
      Text(l.smsSentToday(s.sentToday, s.dailyCap), key: const Key('sms-sent-today'), style: t.bodySmall, textAlign: TextAlign.center),
    ]);
  }
}

/// The hub keeps names of at most 40 characters.
String _short(String s) => s.characters.length <= 40 ? s : s.characters.take(40).toString();
