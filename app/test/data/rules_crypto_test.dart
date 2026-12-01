import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/crypto/crypto.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/rules/rules.dart';
import 'package:sconce/data/rules/timezone.dart';

/// Reads a shared fixture from the repository root.
Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('../contract/fixtures/$name').readAsStringSync()) as Map<String, dynamic>;

/// Objects merge, everything else replaces (same as the Go test).
Object? merge(Object? base, Object? override) {
  if (base is Map<String, dynamic> && override is Map<String, dynamic>) {
    final out = Map<String, dynamic>.of(base);
    override.forEach((k, v) => out[k] = out.containsKey(k) ? merge(out[k], v) : v);
    return out;
  }
  return override;
}

void main() {
  group('rules match contract/fixtures/rules_cases.json', () {
    final file = fixture('rules_cases.json');
    final zone = HubZone.named(file['timezone'] as String);
    final cases = (file['cases'] as List).cast<Map<String, dynamic>>();

    test('fixture file is complete', () => expect(cases.length, greaterThanOrEqualTo(30)));

    for (final c in cases) {
      test(c['name'] as String, () {
        final m = merge(file['base'], c['override']) as Map<String, dynamic>;
        final cam = m['camera'] as Map<String, dynamic>;
        final ev = m['event'] as Map<String, dynamic>;
        final user = m['user'] as Map<String, dynamic>;
        final now = DateTime.parse(m['now'] as String);
        final isArmed = armed(
          cameraId: cam['id'] as String,
          alerts: Alerts.fromJson(cam['alerts'] as Map<String, dynamic>),
          mode: m['mode'] as String,
          modes: Modes.fromJson(m['modes'] as Map<String, dynamic>),
          at: now,
          zone: zone,
        );
        final expectMap = c['expect'] as Map<String, dynamic>;
        expect(isArmed, expectMap['armed'], reason: 'armed');
        final notify = shouldNotify(
          type: ev['type'] as String,
          labels: ((ev['labels'] as List?) ?? const []).cast<String>(),
          cameraId: ev['cameraId'] as String?,
          isArmed: isArmed,
          prefs: NotificationPrefs(
            types: (user['types'] as Map<String, dynamic>).cast<String, bool>(),
            quietHours: QuietHours.fromJson(user['quietHours'] as Map<String, dynamic>),
            labels: ((user['labels'] as Map?) ?? const {}).cast<String, bool>(),
          ),
          snoozes: (user['snoozes'] as List).map((s) => Snooze.fromJson(s as Map<String, dynamic>)).toList(),
          at: now,
          zone: zone,
        );
        expect(notify, expectMap['notify'], reason: 'notify');
      });
    }
  });

  test('parseClock', () {
    expect(parseClock('00:00'), 0);
    expect(parseClock('06:30'), 390);
    expect(parseClock('24:00'), 1440);
    for (final bad in ['6:30', '25:00', '12:60', '24:01', 'ab:cd', '']) {
      expect(parseClock(bad), isNull, reason: bad);
    }
  });

  group('crypto matches contract/fixtures/crypto_cases.json', () {
    final v = fixture('crypto_cases.json');
    final s = v['setup'] as Map<String, dynamic>;
    final hubId = s['hubId'] as String, code = s['claimCode'] as String;

    test('setup key, temporary Wi-Fi, proofs', () async {
      final k = await setupKey(code, hubId);
      expect(k.map((b) => b.toRadixString(16).padLeft(2, '0')).join(), s['kSetupHex']);
      expect(softApSsid(hubId), s['softApSsid']);
      expect(await softApPassword(code, hubId), s['softApPassword']);
      final cn = base64Decode(s['clientNonce'] as String), hn = base64Decode(s['hubNonce'] as String);
      expect(base64Encode(await hubSetupProof(k, cn, hn, s['certSha256'] as String)), s['hubProof']);
      expect(base64Encode(await appSetupProof(k, hn, cn)), s['appProof']);
      final ks = await setupSessionKey(k, cn, hn);
      expect(ks.map((b) => b.toRadixString(16).padLeft(2, '0')).join(), s['kSessionHex']);
    });

    for (final c in (v['seal'] as List).cast<Map<String, dynamic>>()) {
      test('opens: ${c['name']}', () async {
        final key = base64Decode(c['key'] as String);
        final plain = await openSealed(key, base64Decode(c['sealed'] as String), c['aad'] as String);
        expect(utf8.decode(plain), c['plaintext']);
        await expectLater(openSealed(key, base64Decode(c['sealed'] as String), 'wrong aad'), throwsA(anything));
      });
    }

    test('seal round trip', () async {
      final key = randomBytes(32);
      final sealed = await seal(key, utf8.encode('hello'), 'aad');
      expect(utf8.decode(await openSealed(key, sealed, 'aad')), 'hello');
    });

    test('base32', () {
      expect(base32Encode(utf8.encode('foobar')), 'MZXW6YTBOI');
      expect(base32Encode(utf8.encode('f')), 'MY');
    });
  });
}
