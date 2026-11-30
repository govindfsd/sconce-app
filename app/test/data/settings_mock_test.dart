// Account and device settings against the mock: profile and photo, renaming the hub in both
// places, removing a camera, and deleting the account (which must release and wipe the hub).
@Timeout(Duration(seconds: 180))
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/models/models.dart';

import 'mock_hub_harness.dart';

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

  test('profile, photo, hub name, camera removal, account deletion', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {hub.hubId: LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
      )),
      secureStoreProvider.overrideWithValue(hub.store),
      authServiceProvider.overrideWithValue(hub.auth),
      installIdProvider.overrideWithValue('install-settings'),
    ]);
    addTearDown(c.dispose);
    final relay = c.read(relayApiProvider);

    // Profile.
    final p = await relay.updateMe(displayName: 'Priya K', phone: '+919876543210', emergencyContact: const EmergencyContact(name: 'Ravi', phone: '+919123456789'));
    expect(p.displayName, 'Priya K');
    expect((await relay.me()).emergencyContact!.name, 'Ravi');
    await expectLater(relay.updateMe(phone: '12345'), throwsA(isA<ApiError>().having((e) => e.code, 'code', 'VALIDATION')));

    // Photo: uploaded, then readable only when signed in (through RelayApi.photo).
    final jpeg = [0xff, 0xd8, ...List.filled(500, 7), 0xff, 0xd9];
    final url = await relay.uploadPhoto(jpeg);
    expect((await relay.me()).photoUrl, url);
    expect(await relay.photo(url), jpeg);
    await relay.deletePhoto();
    expect((await relay.me()).photoUrl, isNull);

    // Hub name in both places; "hub offline" choice comes back in my hubs.
    final client = await c.read(hubClientProvider(hub.hubId).future);
    await relay.renameHub(hub.hubId, 'Amma house');
    await client.rename('Amma house');
    expect((await relay.myHubs()).single.name, 'Amma house');
    expect((await client.hub()).name, 'Amma house');
    await relay.setNotifyHubOffline(hub.hubId, false);
    expect((await relay.myHubs()).single.notifyHubOffline, isFalse);

    // Remove the camera: gone from the hub and from every mode.
    await client.removeCamera(hub.cameraId);
    expect(await client.cameras(), isEmpty);
    expect((await client.modes()).away.cameraIds, isEmpty);

    // Delete the account: the relay forgets it and the hub is released and wiped.
    await relay.deleteAccount();
    final st = await mock.state();
    expect(st['claimed'], isFalse);
    expect(st['members'], isNull);
    await expectLater(relay.myHubs(), completion(isEmpty));
  });
}
