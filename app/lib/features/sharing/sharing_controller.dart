// Sharing a home (docs/api-contract.md section 5.3): members, invites by share link, roles,
// removal (access ends at once), leaving, and accepting an invite.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../data/models/models.dart';
import '../../data/relay/relay_api.dart';
import '../../data/storage/secure_store.dart';

class MembersState {
  const MembersState({required this.members, required this.invites, required this.myUid, required this.myRole, required this.hubName});
  final List<Member> members;
  final List<Invite> invites;
  final String myUid;
  final String myRole;
  final String hubName;

  bool get canManage => myRole == 'owner' || myRole == 'admin';

  /// Owners and admins manage everyone except the owner and themselves (they leave instead).
  bool canChange(Member m) => canManage && m.role != 'owner' && m.uid != myUid;

  MembersState copy({List<Member>? members, List<Invite>? invites}) =>
      MembersState(members: members ?? this.members, invites: invites ?? this.invites, myUid: myUid, myRole: myRole, hubName: hubName);
}

class MembersController extends AsyncNotifier<MembersState> {
  MembersController(this.hubId);
  final String hubId;
  RelayApi get _relay => ref.read(relayApiProvider);

  @override
  Future<MembersState> build() async {
    final relay = ref.watch(relayApiProvider);
    final user = await ref.watch(authUserProvider.future);
    final hubs = await ref.watch(myHubsProvider.future);
    final me = hubs.where((h) => h.hubId == hubId).firstOrNull;
    final role = me?.role ?? 'viewer';
    final members = await relay.members(hubId);
    final invites = role == 'owner' || role == 'admin' ? await relay.hubInvites(hubId) : const <Invite>[];
    return MembersState(members: members, invites: invites, myUid: user?.uid ?? '', myRole: role, hubName: me?.name ?? '');
  }

  Future<void> _reload() async {
    final relay = _relay;
    final cur = state.requireValue;
    final (members, invites) = await (relay.members(hubId), cur.canManage ? relay.hubInvites(hubId) : Future.value(const <Invite>[])).wait;
    if (ref.mounted) state = AsyncData(cur.copy(members: members, invites: invites));
  }

  /// Creates an invite and returns it; the screen then shares the link.
  Future<Invite> invite(String email, String role) async {
    final inv = await _relay.invite(hubId, email: email.trim(), role: role);
    await _reload();
    return inv;
  }

  Future<void> cancelInvite(String inviteId) async {
    await _relay.cancelInvite(hubId, inviteId);
    await _reload();
  }

  Future<void> setRole(String uid, String role) async {
    await _relay.setRole(hubId, uid, role);
    await _reload();
  }

  /// Access ends at once: the relay revokes their tokens and the hub closes their streams.
  Future<void> remove(String uid) async {
    await _relay.removeMember(hubId, uid);
    await _reload();
  }

  /// Leaves this home. The caller then returns to the home screen.
  Future<void> leave() async {
    await _relay.removeMember(hubId, 'me');
    ref.invalidate(myHubsProvider);
  }
}

final membersProvider = AsyncNotifierProvider.autoDispose.family<MembersController, MembersState, String>(MembersController.new);

/// The link to share: the relay's invite link plus the hub's certificate fingerprint after
/// `#`, which never reaches any server (contract 5.3). The invited app pins it on joining.
String inviteLink(Invite inv, String? pin) => pin == null || pin.isEmpty ? inv.link : '${inv.link}#fp=$pin';

/// Shares text through the phone's share sheet (WhatsApp, SMS, email).
typedef TextSharer = Future<void> Function(String text);
final textSharerProvider = Provider<TextSharer>((ref) => (text) async {
      await SharePlus.instance.share(ShareParams(text: text));
    });

// ---------------------------------------------------------------------------
// Invites for me

/// Fingerprints that came with invite links opened on this phone, by invite ID. Trusted over
/// the relay's copy, because they came from the inviting phone directly.
class InvitePins {
  InvitePins(this._store);
  final SecureStore _store;

  Future<void> remember(String inviteId, String pin) => _store.write('invite-pin.$inviteId', pin);

  Future<String?> take(String inviteId) async {
    final v = await _store.read('invite-pin.$inviteId');
    if (v != null) await _store.delete('invite-pin.$inviteId');
    return v;
  }
}

final invitePinsProvider = Provider<InvitePins>((ref) => InvitePins(ref.watch(secureStoreProvider)));

class MyInvitesController extends AsyncNotifier<List<Invite>> {
  @override
  Future<List<Invite>> build() async {
    final user = await ref.watch(authUserProvider.future);
    if (user == null || !user.emailVerified) return const [];
    return ref.watch(relayApiProvider).myInvites();
  }

  /// Joins the home. Pins the hub certificate from the invite link when there was one.
  Future<MyHub> accept(String inviteId) async {
    final hub = await ref.read(relayApiProvider).acceptInvite(inviteId);
    final pin = await ref.read(invitePinsProvider).take(inviteId);
    if (pin != null) await ref.read(pinStoreProvider).set(hub.hubId, pin);
    ref.invalidate(myHubsProvider);
    ref.invalidateSelf();
    return hub;
  }

  Future<void> decline(String inviteId) async {
    await ref.read(relayApiProvider).declineInvite(inviteId);
    await ref.read(invitePinsProvider).take(inviteId);
    ref.invalidateSelf();
  }
}

final myInvitesProvider = AsyncNotifierProvider.autoDispose<MyInvitesController, List<Invite>>(MyInvitesController.new);

/// Reads `https://<domain>/i/<inviteId>#fp=<sha256>` (or the same path inside the app).
({String inviteId, String? pin})? parseInviteLink(Uri u) {
  final seg = u.pathSegments;
  final i = seg.indexOf('i');
  if (i < 0 || i + 1 >= seg.length || seg[i + 1].isEmpty) return null;
  final fp = Uri.splitQueryString(u.fragment)['fp'];
  final pin = fp != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(fp) ? fp : null;
  return (inviteId: seg[i + 1], pin: pin);
}
