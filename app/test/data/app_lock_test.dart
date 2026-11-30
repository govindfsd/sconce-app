import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/lock/app_lock.dart';

void main() {
  test('PIN is stored only as a salted hash and checked', () async {
    final s = MemorySecureStore();
    final lock = AppLockStore(s);
    expect((await lock.settings()).enabled, isFalse);
    await lock.enable('2580', biometrics: true);
    final st = await lock.settings();
    expect(st.enabled && st.biometrics && st.asked, isTrue);
    expect(s.data.values.any((v) => v.contains('2580')), isFalse);
    expect(await lock.checkPin('2580'), PinResult.ok);
    expect(await lock.checkPin('1111'), PinResult.wrong);

    // The same PIN enabled again gets a new salt.
    final first = s.data['lock.pin'];
    await lock.enable('2580', biometrics: false);
    expect(s.data['lock.pin'], isNot(first));
  });

  test('5 wrong PINs: wait 30 s; 10 wrong: sign in again', () async {
    var now = DateTime(2026, 11, 30, 12);
    await withClock(Clock(() => now), () async {
      final lock = AppLockStore(MemorySecureStore());
      await lock.enable('2580', biometrics: false);
      for (var i = 0; i < 4; i++) {
        expect(await lock.checkPin('0000'), PinResult.wrong);
      }
      expect(await lock.checkPin('0000'), PinResult.wait);
      expect(await lock.waitSeconds(), greaterThan(25));
      // Even the right PIN waits.
      expect(await lock.checkPin('2580'), PinResult.wait);
      now = now.add(const Duration(seconds: 31));
      expect(await lock.waitSeconds(), 0);
      for (var i = 0; i < 4; i++) {
        expect(await lock.checkPin('0000'), PinResult.wrong);
      }
      expect(await lock.checkPin('0000'), PinResult.signOut);
    });
  });

  test('a right PIN resets the count; disabling and clearing forget everything', () async {
    final s = MemorySecureStore();
    final lock = AppLockStore(s);
    await lock.enable('2580', biometrics: false);
    for (var i = 0; i < 4; i++) {
      await lock.checkPin('0000');
    }
    expect(await lock.checkPin('2580'), PinResult.ok);
    expect(await lock.checkPin('0000'), PinResult.wrong); // count started again
    await lock.disable();
    expect((await lock.settings()).enabled, isFalse);
    expect(s.data.containsKey('lock.pin'), isFalse);
    await lock.clear();
    expect(s.data.keys.where((k) => k.startsWith('lock.')), isEmpty);
  });
}
