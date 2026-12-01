import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../lock/app_lock.dart';
import '../notifications/push.dart';

/// Signs out on this phone: stops pushes to it, forgets hub tokens and the app lock.
Future<void> signOutHere(WidgetRef ref) async {
  try {
    await ref.read(relayApiProvider).removeDevice(ref.read(installIdProvider));
  } catch (_) {
    // Offline: the relay drops the device when its push token stops working.
  }
  ref.read(hubTokensProvider).clear();
  await ref.read(homeKeysProvider).clear();
  await ref.read(appLockStoreProvider).clear();
  await ref.read(authServiceProvider).signOut();
  ref.invalidate(appLockProvider);
}
