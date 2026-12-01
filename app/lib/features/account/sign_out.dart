import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../lock/app_lock.dart';
import '../../data/models/models.dart' show MyHub;
import '../notifications/push.dart';
import '../settings/presence.dart';

/// Signs out on this phone: stops pushes to it, forgets hub tokens and the app lock.
Future<void> signOutHere(WidgetRef widgetRef) async {
  // Signing out closes the screen that asked; the clean-up must still run to the end.
  final ref = widgetRef.app;
  try {
    await ref.read(relayApiProvider).removeDevice(ref.read(installIdProvider));
  } catch (_) {
    // Offline: the relay drops the device when its push token stops working.
  }
  await stopPresence(ref.read(presenceWatcherProvider), ref.read(myHubsProvider).value ?? const []);
  ref.read(hubTokensProvider).clear();
  await ref.read(homeKeysProvider).clear();
  await ref.read(appLockStoreProvider).clear();
  await ref.read(authServiceProvider).signOut();
  ref.invalidate(appLockProvider);
}

/// This phone stops taking part in arming by location for every home (signing out, deleting
/// the account): the geofence goes, the home position is forgotten, the hub is told "off".
Future<void> stopPresence(PresenceWatcher watcher, List<MyHub> hubs) async {
  for (final h in hubs) {
    try {
      if (await watcher.isOn(h.hubId)) await watcher.stop(h.hubId);
    } catch (_) {}
  }
}
