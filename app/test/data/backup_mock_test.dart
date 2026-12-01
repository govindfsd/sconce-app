// Cloud backup against the mock (Phase 3): off by default; marking a clip important puts an
// encrypted copy in the store; the phone downloads it through the relay alone and opens it with
// the home key; un-marking deletes it.
@Timeout(Duration(seconds: 180))
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/crypto/crypto.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/features/notifications/push.dart';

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

  test('important clips are backed up sealed, opened with the home key, deleted when un-marked', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(AppConfig(relayUrl: mock.relay, fixedHubs: {hub.hubId: LocalAddress('127.0.0.1', mock.hubPort)}, devAuth: true, useMdns: false)),
      secureStoreProvider.overrideWithValue(hub.store),
      authServiceProvider.overrideWithValue(hub.auth),
      installIdProvider.overrideWithValue('install-backup'),
    ]);
    addTearDown(c.dispose);
    final client = await c.read(hubClientProvider(hub.hubId).future);
    final relay = c.read(relayApiProvider);

    expect((await client.backup()).enabled, isFalse);
    final ev = await mock.raiseEvent('motion', cameraId: hub.cameraId);
    final id = ev['id'] as String;
    await client.markImportant(id, true);
    await client.setBackup(enabled: true);

    var clips = await relay.backups(hub.hubId);
    for (var i = 0; i < 50 && clips.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      clips = await relay.backups(hub.hubId);
    }
    expect(clips.single.eventId, id);
    expect((await client.event(id)).backedUp, isTrue);

    final sealed = await relay.downloadBackup(hub.hubId, clips.single.id);
    expect(utf8.decode(sealed.sublist(0, 64), allowMalformed: true), isNot(contains('ftyp')), reason: 'only ciphertext leaves the house');
    final key = await c.read(homeKeysProvider).key(hub.hubId, clips.single.keyId);
    final clip = await openSealed(key!, sealed, '${hub.hubId}|$id|clip');
    expect(utf8.decode(clip.sublist(4, 8)), 'ftyp');

    await client.markImportant(id, false);
    for (var i = 0; i < 50 && clips.isNotEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      clips = await relay.backups(hub.hubId);
    }
    expect(clips, isEmpty);
  });
}
