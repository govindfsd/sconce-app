import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/sharing/sharing_controller.dart';

import 'app_test_helpers.dart';

const hubId = 'HUB-1';
final pin = 'ab' * 32;

class PeopleRelay extends RelayApi {
  PeopleRelay(AuthService auth, {this.myRole = 'owner'}) : super(baseUrl: Uri.parse('http://relay.invalid'), auth: auth);
  final String myRole;
  late List<Member> people = [
    Member(uid: auth.currentUser!.uid, displayName: 'Priya', email: 'priya@example.com', role: myRole),
    const Member(uid: 'u-amma', displayName: 'Amma', email: 'amma@example.com', role: 'viewer'),
  ];
  List<Invite> pending = [
    Invite(id: 'inv-1', hubId: hubId, email: 'ravi@example.com', role: 'viewer', link: 'https://sconce.example/i/inv-1', expiresAt: DateTime(2026, 12, 7)),
  ];
  final roles = <(String, String)>[];
  final removed = <String>[];

  @override
  Future<List<Member>> members(String hubId) async => people;
  @override
  Future<List<Invite>> hubInvites(String hubId) async => pending;
  @override
  Future<Invite> invite(String hubId, {required String email, required String role}) async {
    if (email == 'amma@example.com') throw ApiError('CONFLICT', status: 409);
    final inv = Invite(id: 'inv-2', hubId: hubId, email: email.toLowerCase(), role: role, link: 'https://sconce.example/i/inv-2');
    pending = [...pending, inv];
    return inv;
  }

  @override
  Future<void> setRole(String hubId, String uid, String role) async {
    roles.add((uid, role));
    people = [for (final m in people) m.uid == uid ? m.copyWith(role: role) : m];
  }

  @override
  Future<void> removeMember(String hubId, String uid) async {
    removed.add(uid);
    people = people.where((m) => m.uid != uid).toList();
  }
}

class HomeHub extends HubClient {
  HomeHub(RelayApi relay)
      : super(
          hubId: hubId,
          pin: pin,
          connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})),
          tokens: HubTokens(relay, sid: 's'),
        );
  @override
  HubPath? get path => HubPath.local;
  @override
  Future<Hub> hub() async => const Hub(id: hubId, name: 'Kumar home', mode: 'away');
  @override
  Future<List<Camera>> cameras() async => const [];
}

class QuietRealtime extends HubRealtime {
  QuietRealtime(super.client);
  @override
  Stream<HubMessage> get messages => const Stream.empty();
  @override
  void start() {}
  @override
  Future<void> dispose() async {}
}

Future<(PeopleRelay, List<String>)> openPeople(WidgetTester tester, {String role = 'owner'}) async {
  phoneSize(tester);
  late PeopleRelay relay;
  final shared = <String>[];
  final store = MemorySecureStore()..data['pin.$hubId'] = pin;
  final overrides = <Override>[
    relayApiProvider.overrideWith((ref) => relay = PeopleRelay(ref.watch(authServiceProvider), myRole: role)),
    pinStoreProvider.overrideWithValue(PinStore(store)),
    hubClientProvider.overrideWith((ref, id) async => HomeHub(ref.watch(relayApiProvider))),
    hubRealtimeProvider.overrideWith((ref, id) async => QuietRealtime(await ref.watch(hubClientProvider(id).future))),
    textSharerProvider.overrideWithValue((text) async => shared.add(text)),
  ];
  final auth = await pumpApp(tester, hubs: [MyHub(hubId: hubId, name: 'Kumar home', role: role)], overrides: overrides);
  await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
  await settleUntil(tester, find.text('Add your first camera'));
  await tester.tap(find.text('Settings'));
  await settleUntil(tester, find.byKey(const Key('settings-people')));
  await tester.tap(find.byKey(const Key('settings-people')));
  await settleUntil(tester, find.text('Amma'));
  await settle(tester, const Duration(milliseconds: 800)); // let the page transition finish
  return (relay, shared);
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await settle(tester);
}

void main() {
  testWidgets('owner sees everyone and pending invites; invites by share link with the hub fingerprint', (tester) async {
    final (relay, shared) = await openPeople(tester);
    expect(find.text('Priya (you)'), findsOneWidget);
    expect(find.text('Viewer · amma@example.com'), findsOneWidget);
    expect(find.text('ravi@example.com'), findsOneWidget);
    expect(find.textContaining('link works until 7 Dec'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('invite')));
    await settleUntil(tester, find.byKey(const Key('invite-email')));
    await tester.enterText(find.byKey(const Key('invite-email')), 'not an email');
    await tapAndSettle(tester, find.byKey(const Key('share-invite')));
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(shared, isEmpty);

    await tester.enterText(find.byKey(const Key('invite-email')), 'amma@example.com');
    await tapAndSettle(tester, find.byKey(const Key('share-invite')));
    expect(find.text('This person is already in your home.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('invite-email')), 'Cousin@Example.com');
    await tapAndSettle(tester, find.byKey(const Key('role-admin')));
    await tapAndSettle(tester, find.byKey(const Key('share-invite')));
    expect(shared.single, contains('cousin@example.com'));
    expect(shared.single, contains('Kumar home'));
    expect(shared.single, contains('https://sconce.example/i/inv-2#fp=$pin'));
    await settleUntil(tester, find.text('cousin@example.com'));
    expect(relay.pending.last.role, 'admin');
  });

  testWidgets('owner makes someone admin, then removes them after confirming', (tester) async {
    final (relay, _) = await openPeople(tester);
    await tapAndSettle(tester, find.byKey(const Key('member-u-amma')));
    await tapAndSettle(tester, find.byKey(const Key('make-admin')));
    expect(relay.roles.single, ('u-amma', 'admin'));
    await settleUntil(tester, find.text('Admin · amma@example.com'));

    await tapAndSettle(tester, find.byKey(const Key('member-u-amma')));
    await tapAndSettle(tester, find.byKey(const Key('remove')));
    expect(find.text('Remove Amma?'), findsOneWidget);
    expect(find.textContaining('straight away'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm')));
    expect(relay.removed, ['u-amma']);
    await settleUntil(tester, find.text('Amma no longer has access'));
    expect(find.text('Amma'), findsNothing);
  });

  testWidgets('a viewer cannot invite or change others, and can leave', (tester) async {
    final (relay, _) = await openPeople(tester, role: 'viewer');
    expect(find.byKey(const Key('invite')), findsNothing);
    expect(find.text('ravi@example.com'), findsNothing); // invites are for managers
    await tester.tap(find.byKey(const Key('member-u-amma')));
    await settle(tester);
    expect(find.byKey(const Key('make-admin')), findsNothing);

    await tapAndSettle(tester, find.byKey(const Key('leave')));
    expect(find.text('Leave Kumar home?'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm')));
    expect(relay.removed, ['me']);
  });

  testWidgets('an invited person sees the invite on home and joins', (tester) async {
    phoneSize(tester);
    final invites = MemoryInvites([
      const Invite(id: 'inv-9', hubId: hubId, hubName: 'Kumar home', role: 'viewer', invitedBy: InvitedBy(displayName: 'Priya')),
    ]);
    final auth = await pumpApp(tester, invites: invites);
    await auth.signUp(email: 'amma@example.com', password: 'password1', displayName: 'Amma');
    await settleUntil(tester, find.text('Priya invited you to Kumar home'));
    expect(find.text('You will be able to watch the cameras and get alerts.'), findsOneWidget);
    expect(find.text("Let's set up your hub"), findsOneWidget); // still offered below
    await tapAndSettle(tester, find.byKey(const Key('join')));
    expect(invites.accepted, ['inv-9']);
    await settleUntil(tester, find.text('You joined Kumar home'));
  });

  test('invite links: fingerprint after #, never in the path or query', () {
    final p = parseInviteLink(Uri.parse('https://sconce.example/i/inv_abc#fp=$pin'))!;
    expect(p.inviteId, 'inv_abc');
    expect(p.pin, pin);
    expect(parseInviteLink(Uri.parse('https://sconce.example/i/inv_abc#fp=nothex'))!.pin, isNull);
    expect(parseInviteLink(Uri.parse('https://sconce.example/other')), isNull);
    const inv = Invite(id: 'x', hubId: 'h', role: 'viewer', link: 'https://sconce.example/i/x');
    expect(inviteLink(inv, pin), 'https://sconce.example/i/x#fp=$pin');
    expect(inviteLink(inv, null), 'https://sconce.example/i/x');
  });
}
