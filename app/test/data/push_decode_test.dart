import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/crypto/crypto.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/notifications/push.dart';

void main() {
  const hubId = 'HUB-1', eventId = 'evt_1';
  final k1 = randomBytes(32), k2 = randomBytes(32);
  final jpeg = [0xff, 0xd8, 1, 2, 3, 0xff, 0xd9];

  Future<Map<String, String>> push(List<int> key, String keyId, {String? type}) async => {
        'v': '1',
        'kind': 'event',
        'hubId': hubId,
        'eventId': eventId,
        'keyId': keyId,
        'enc': base64Encode(await seal(key, utf8.encode(jsonEncode({'type': type ?? 'motion', 'cameraId': 'C', 'cameraName': 'Front door', 'startedAt': '2026-11-30T21:04:11+05:30'})), '$hubId|$eventId')),
        'blobId': 'blob_1',
      };

  test('decrypts text and thumbnail; fetches a new home key once and keeps it', () async {
    var fetches = 0;
    final store = MemorySecureStore();
    final keys = HomeKeys(store, (h) async {
      fetches++;
      return (keyId: 'k2', key: k2, all: {'k2': k2, 'k1': k1});
    });
    final blob = await seal(k2, jpeg, '$hubId|$eventId|thumb');
    final n = await decodePush(await push(k2, 'k2'), keys: keys, blob: (_) async => blob) as EventNotice;
    expect(n.cameraName, 'Front door');
    expect(n.type, 'motion');
    expect(n.thumbnail, jpeg);
    expect(n.startedAt.toUtc(), DateTime.utc(2026, 11, 30, 15, 34, 11));
    // An older key from before someone left still opens, without asking the hub again.
    final older = await decodePush(await push(k1, 'k1'), keys: keys, blob: (_) async => blob) as EventNotice;
    expect(older.thumbnail, isNull); // thumbnail sealed with the other key: text still shows
    expect(fetches, 1);
  });

  test('tampered, wrong key or unknown kind: nothing is shown but the plain fallback', () async {
    final keys = HomeKeys(MemorySecureStore(), (h) async => (keyId: 'k1', key: k1, all: {'k1': k1}));
    final good = await push(k1, 'k1');
    final tampered = {...good, 'enc': base64Encode(base64Decode(good['enc']!)..[20] ^= 1)};
    expect(await decodePush(tampered, keys: keys, blob: (_) async => []), isNull);
    expect(await decodePush(await push(k2, 'k1'), keys: keys, blob: (_) async => []), isNull);
    expect(await decodePush({'v': '1', 'kind': 'surprise', 'hubId': hubId}, keys: keys, blob: (_) async => []), isNull);
    expect(await decodePush({'v': '1', 'kind': 'hub_offline', 'hubId': hubId}, keys: keys, blob: (_) async => []), isA<HubOnlineNotice>());
  });
}
