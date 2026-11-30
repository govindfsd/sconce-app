import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/errors.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import 'sharing_controller.dart';

String roleName(AppLocalizations l, String r) => switch (r) { 'owner' => l.roleOwner, 'admin' => l.roleAdmin, _ => l.roleViewer };

class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = membersProvider(hubId);
    final s = ref.watch(p);
    return Scaffold(
      appBar: AppBar(title: Text(l.peopleTitle)),
      floatingActionButton: s.value?.canManage == true
          ? FloatingActionButton.extended(
              key: const Key('invite'),
              onPressed: () => context.push('/settings/people/$hubId/invite'),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l.peopleInvite),
            )
          : null,
      body: switch (s) {
        AsyncData(:final value) => RefreshIndicator(onRefresh: () => ref.refresh(p.future), child: _List(state: value, hubId: hubId)),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(p)),
        _ => const LoadingView(),
      },
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.state, required this.hubId});
  final MembersState state;
  final String hubId;

  void _say(BuildContext context, String t) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t)));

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

  Future<void> _memberActions(BuildContext context, WidgetRef ref, Member m) async {
    final l = AppLocalizations.of(context);
    final c = ref.read(membersProvider(hubId).notifier);
    final name = m.displayName.isEmpty ? m.email : m.displayName;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (s) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(name, style: Theme.of(s).textTheme.titleMedium), subtitle: Text(m.email)),
          if (m.role == 'viewer')
            ListTile(key: const Key('make-admin'), leading: const Icon(Icons.admin_panel_settings_outlined), title: Text(l.peopleMakeAdmin), subtitle: Text(l.roleAdminHint), onTap: () => Navigator.pop(s, 'admin')),
          if (m.role == 'admin')
            ListTile(key: const Key('make-viewer'), leading: const Icon(Icons.visibility_outlined), title: Text(l.peopleMakeViewer), subtitle: Text(l.roleViewerHint), onTap: () => Navigator.pop(s, 'viewer')),
          ListTile(
            key: const Key('remove'),
            leading: Icon(Icons.person_remove_outlined, color: Theme.of(s).colorScheme.error),
            title: Text(l.peopleRemove, style: TextStyle(color: Theme.of(s).colorScheme.error)),
            onTap: () => Navigator.pop(s, 'remove'),
          ),
        ]),
      ),
    );
    if (action == null || !context.mounted) return;
    try {
      if (action == 'remove') {
        if (!await _confirm(context, l.peopleRemoveTitle(name), l.peopleRemoveBody, l.peopleRemove)) return;
        await c.remove(m.uid);
        if (context.mounted) _say(context, l.peopleRemoved(name));
      } else {
        await c.setRole(m.uid, action);
      }
    } catch (e) {
      if (context.mounted) _say(context, errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = ref.read(membersProvider(hubId).notifier);
    final me = state.members.where((m) => m.uid == state.myUid).firstOrNull;
    return ListView(padding: const EdgeInsets.only(bottom: 96), physics: const AlwaysScrollableScrollPhysics(), children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(l.peopleIntro, style: t.bodyLarge)),
      for (final m in state.members)
        ListTile(
          key: Key('member-${m.uid}'),
          leading: CircleAvatar(child: Text((m.displayName.isNotEmpty ? m.displayName : m.email).characters.first.toUpperCase())),
          title: Text(m.uid == state.myUid ? l.peopleYou(m.displayName.isEmpty ? m.email : m.displayName) : (m.displayName.isEmpty ? m.email : m.displayName)),
          subtitle: Text(m.displayName.isEmpty ? roleName(l, m.role) : '${roleName(l, m.role)} · ${m.email}'),
          trailing: state.canChange(m) ? const Icon(Icons.more_vert) : null,
          onTap: state.canChange(m) ? () => _memberActions(context, ref, m) : null,
        ),
      for (final inv in state.invites)
        ListTile(
          key: Key('invite-${inv.id}'),
          leading: const CircleAvatar(child: Icon(Icons.mail_outline)),
          title: Text(inv.email),
          subtitle: Text(inv.expiresAt == null
              ? '${roleName(l, inv.role)} · ${l.peopleInvited}'
              : '${roleName(l, inv.role)} · ${l.peopleInvitedUntil(DateFormat('d MMM', Localizations.localeOf(context).toString()).format(inv.expiresAt!.toLocal()))}'),
          trailing: PopupMenuButton<String>(
            key: Key('invite-menu-${inv.id}'),
            onSelected: (v) async {
              try {
                if (v == 'cancel') {
                  await c.cancelInvite(inv.id);
                } else {
                  final pin = await ref.read(pinStoreProvider).get(hubId);
                  final user = ref.read(authUserProvider).value;
                  if (!context.mounted) return;
                  await ref.read(textSharerProvider)(l.inviteMessage(user?.displayName ?? '', state.hubName, inv.email, inviteLink(inv, pin)));
                }
              } catch (e) {
                if (context.mounted) _say(context, errorMessage(l, e));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'share', child: Text(l.peopleShareAgain)),
              PopupMenuItem(key: const Key('cancel-invite'), value: 'cancel', child: Text(l.peopleCancelInvite)),
            ],
          ),
        ),
      if (me != null && me.role != 'owner') ...[
        const Divider(height: 32),
        ListTile(
          key: const Key('leave'),
          leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
          title: Text(l.peopleLeave, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          onTap: () async {
            if (!await _confirm(context, l.peopleLeaveTitle(state.hubName), l.peopleLeaveBody, l.peopleLeave)) return;
            try {
              await c.leave();
              if (context.mounted) context.go('/home');
            } catch (e) {
              if (context.mounted) _say(context, errorMessage(l, e));
            }
          },
        ),
      ],
    ]);
  }
}

class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key, required this.hubId});
  final String hubId;
  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  final _email = TextEditingController();
  String _role = 'viewer';
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = l.authErrorInvalidEmail);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final inv = await ref.read(membersProvider(widget.hubId).notifier).invite(email, _role);
      final pin = await ref.read(pinStoreProvider).get(widget.hubId);
      final hubName = ref.read(membersProvider(widget.hubId)).value?.hubName ?? '';
      final me = ref.read(authUserProvider).value;
      await ref.read(textSharerProvider)(l.inviteMessage(me?.displayName ?? '', hubName, inv.email, inviteLink(inv, pin)));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.inviteCreated)));
      context.pop();
    } on ApiError catch (e) {
      setState(() => _error = switch (e.code) {
            'CONFLICT' => l.inviteAlreadyMember,
            'RATE_LIMITED' => l.inviteTooMany,
            _ => errorMessage(l, e),
          });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.inviteTitle)),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextField(
            key: const Key('invite-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(labelText: l.inviteEmail, helperText: l.inviteEmailHint, errorText: _error),
          ),
          const SizedBox(height: 24),
          Text(l.inviteRole, style: t.titleMedium),
          RadioGroup<String>(
            groupValue: _role,
            onChanged: (v) => setState(() => _role = v!),
            child: Column(children: [
              RadioListTile<String>(key: const Key('role-viewer'), value: 'viewer', title: Text(l.roleViewer), subtitle: Text(l.roleViewerHint)),
              RadioListTile<String>(key: const Key('role-admin'), value: 'admin', title: Text(l.roleAdmin), subtitle: Text(l.roleAdminHint)),
            ]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('share-invite'),
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.share_outlined),
            label: Text(l.inviteShare),
          ),
          const SizedBox(height: 8),
          Text(l.inviteHow, style: t.bodyMedium, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

/// Shown on the home screen for each invite waiting for this account.
class InviteCard extends ConsumerStatefulWidget {
  const InviteCard({super.key, required this.invite});
  final Invite invite;
  @override
  ConsumerState<InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends ConsumerState<InviteCard> {
  bool _busy = false;

  Future<void> _do(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(AppLocalizations.of(context), e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final inv = widget.invite;
    final c = ref.read(myInvitesProvider.notifier);
    return Card(
      key: Key('invite-card-${inv.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.invitedCardTitle(inv.invitedBy.displayName.isEmpty ? l.roleOwner : inv.invitedBy.displayName, inv.hubName),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(inv.role == 'admin' ? l.invitedCardBodyAdmin : l.invitedCardBodyViewer),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton(key: const Key('decline'), onPressed: _busy ? null : () => _do(() => c.decline(inv.id)), child: Text(l.invitedDecline)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('join'),
                onPressed: _busy
                    ? null
                    : () => _do(() async {
                          final hub = await c.accept(inv.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.invitedJoined(hub.name))));
                          }
                        }),
                child: Text(l.invitedJoin),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Opened from an invite link: remembers the fingerprint, then shows the invite on home.
class InviteLinkScreen extends ConsumerStatefulWidget {
  const InviteLinkScreen({super.key, required this.link});
  final Uri link;
  @override
  ConsumerState<InviteLinkScreen> createState() => _InviteLinkScreenState();
}

class _InviteLinkScreenState extends ConsumerState<InviteLinkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final parsed = parseInviteLink(widget.link);
      if (parsed != null && parsed.pin != null) await ref.read(invitePinsProvider).remember(parsed.inviteId, parsed.pin!);
      ref.invalidate(myInvitesProvider);
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: LoadingView(label: AppLocalizations.of(context).invitedOpenTitle));
}
