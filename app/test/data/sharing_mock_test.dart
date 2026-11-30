// Sharing with two real accounts against the mock: invite by link, accept (pinning the hub
// from the link), viewer limits, make admin, removal ending access at once, leaving, cancelling.
@Timeout(Duration(seconds: 180))
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/sharing/sharing_controller.dart';

import 'mock_hub_harness.dart';

Future<void> until(bool Function() ok, {Duration timeout = const Duration(seconds: 15)}) async {
  final end = DateTime.now().add(timeout);
  while (!ok()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late MockHub mock;
  late bool skip;
  late ClaimedHub hub;
  setUpAll(() async {
    skip = !await MockHub.available();
    if (skip) return;
    mock = await MockHub.start();
    hub = await mock.claimWithCamera();
  });
  tearDownAll(() async {
    if (!skip) await mock.stop();
  });

  ProviderContainer app(AuthService auth, SecureStore store, String install) {
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {hub.hubId: LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
      )),
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue(install),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('invite, accept, roles, removal ends access at once, leave, cancel', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final owner = app(hub.auth, hub.store, 'owner-phone');
    final ownerPeople = membersProvider(hub.hubId);
    final keepOwner = owner.listen(ownerPeople, (_, _) {});
    addTearDown(keepOwner.close);
    MembersState people() => owner.read(ownerPeople).requireValue;
    await owner.read(ownerPeople.future);
    expect(people().members.single.role, 'owner');
    expect(people().canManage, isTrue);

    // Owner invites a family member; the shared link carries the hub fingerprint after '#'.
    final inv = await owner.read(ownerPeople.notifier).invite('Amma@Example.com', 'viewer');
    expect(people().invites.single.email, 'amma@example.com');
    final link = Uri.parse(inviteLink(inv, await owner.read(pinStoreProvider).get(hub.hubId)));
    expect(link.fragment, 'fp=${hub.pin}');
    final second = await owner.read(ownerPeople.notifier).invite('amma@example.com', 'viewer'); // a second invite is allowed
    expect(people().invites.map((i) => i.id), [inv.id, second.id]); // oldest first
    await owner.read(ownerPeople.notifier).cancelInvite(second.id);
    expect(people().invites.length, 1);

    // The family member opens the link on their phone, signs up, and sees the invite.
    final famStore = MemorySecureStore();
    final famAuth = DevAuthService(famStore);
    await famAuth.init();
    await famAuth.signUp(email: 'amma@example.com', password: 'password1', displayName: 'Amma');
    final fam = app(famAuth, famStore, 'amma-phone');
    final parsed = parseInviteLink(link)!;
    expect(parsed.pin, hub.pin);
    await fam.read(invitePinsProvider).remember(parsed.inviteId, parsed.pin!);
    final keepInvites = fam.listen(myInvitesProvider, (_, _) {});
    addTearDown(keepInvites.close);
    final pending = await fam.read(myInvitesProvider.future);
    expect(pending.single.hubName, 'Home');
    expect(pending.single.role, 'viewer');

    // Someone else cannot use the invite.
    final strangerStore = MemorySecureStore();
    final stranger = DevAuthService(strangerStore);
    await stranger.init();
    await stranger.signUp(email: 'someone@example.com', password: 'password1', displayName: 'X');
    final other = app(stranger, strangerStore, 'x-phone');
    final keepOther = other.listen(myInvitesProvider, (_, _) {});
    addTearDown(keepOther.close);
    expect(await other.read(myInvitesProvider.future), isEmpty);
    await expectLater(other.read(relayApiProvider).acceptInvite(inv.id), throwsA(isA<ApiError>()));

    // Join: the hub is pinned from the link, and the viewer can watch.
    final joined = await fam.read(myInvitesProvider.notifier).accept(inv.id);
    expect(joined.role, 'viewer');
    expect(await fam.read(pinStoreProvider).get(hub.hubId), hub.pin);
    final famClient = await fam.read(hubClientProvider(hub.hubId).future);
    late List<int> snap;
    for (var i = 0; i < 50; i++) {
      try {
        snap = await famClient.snapshot(hub.cameraId);
        break;
      } on ApiError {
        await Future<void>.delayed(const Duration(milliseconds: 100)); // member list reaching the hub
      }
    }
    expect(snap.take(2), [0xff, 0xd8]);

    // A viewer can look at people but not invite or change the mode.
    final famPeople = membersProvider(hub.hubId);
    final keepFam = fam.listen(famPeople, (_, _) {});
    addTearDown(keepFam.close);
    final fp = await fam.read(famPeople.future);
    expect(fp.canManage, isFalse);
    expect(fp.members.length, 2);
    await expectLater(fam.read(famPeople.notifier).invite('cousin@example.com', 'viewer'), throwsA(isA<ApiError>().having((e) => e.code, 'code', 'FORBIDDEN')));
    await expectLater(famClient.setMode('home'), throwsA(isA<ApiError>().having((e) => e.code, 'code', 'FORBIDDEN')));

    // Owner makes them an admin: they can now change the mode.
    owner.invalidate(ownerPeople);
    await owner.read(ownerPeople.future);
    final amma = people().members.firstWhere((m) => m.email == 'amma@example.com');
    await owner.read(ownerPeople.notifier).setRole(amma.uid, 'admin');
    expect(people().members.firstWhere((m) => m.uid == amma.uid).role, 'admin');
    fam.read(hubTokensProvider).clear();
    var changed = false;
    for (var i = 0; i < 50 && !changed; i++) {
      try {
        await famClient.setMode('home');
        changed = true;
      } on ApiError {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    expect(changed, isTrue);

    // Removal: their live connection is closed and the hub refuses them straight away.
    final rt = await fam.read(hubRealtimeProvider(hub.hubId).future);
    final keepRt = fam.listen(hubRealtimeProvider(hub.hubId), (_, _) {});
    addTearDown(keepRt.close);
    await until(() => rt.state == RealtimeState.connected);
    final removedAt = DateTime.now();
    await owner.read(ownerPeople.notifier).remove(amma.uid);
    await until(() => rt.state == RealtimeState.signedOut);
    expect(DateTime.now().difference(removedAt), lessThan(const Duration(seconds: 10)));
    await expectLater(famClient.snapshot(hub.cameraId), throwsA(isA<ApiError>()));
    expect(people().members.length, 1);

    // Invited again, they join and then leave by themselves.
    final again = await owner.read(ownerPeople.notifier).invite('amma@example.com', 'viewer');
    fam.invalidate(myInvitesProvider);
    await fam.read(myInvitesProvider.future);
    await fam.read(myInvitesProvider.notifier).accept(again.id);
    fam.invalidate(famPeople);
    await fam.read(famPeople.future);
    await fam.read(famPeople.notifier).leave();
    expect(await fam.read(myHubsProvider.future), isEmpty);
    owner.invalidate(ownerPeople);
    await owner.read(ownerPeople.future);
    expect(people().members.length, 1);
  });
}
