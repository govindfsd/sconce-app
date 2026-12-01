import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'data/auth/auth_service.dart';
import 'data/auth/firebase_auth_service.dart';
import 'data/auth/firebase_config.dart';
import 'data/crypto/crypto.dart';
import 'data/storage/secure_store.dart';
import 'features/home/shortcuts.dart';
import 'features/notifications/fcm_push.dart';
import 'features/notifications/push.dart';
import 'features/onboarding/onboarding_providers.dart';
import 'features/onboarding/setup_widgets.dart';

/// Run against the mock hub (README): flutter run
/// With Firebase sign-in and pushes: flutter run --dart-define=AUTH=firebase --dart-define-from-file=firebase.json
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  final store = DeviceSecureStore();

  var installId = await store.read('install_id');
  if (installId == null) {
    installId = base32Encode(randomBytes(10));
    await store.write('install_id', installId);
  }

  final AuthService auth;
  SystemNotifications? notifications;
  PushReceiver? push;
  if (config.devAuth) {
    // Development: dev sign-in and the mock relay's push stream, no cloud project.
    final dev = DevAuthService(store);
    await dev.init();
    auth = dev;
  } else {
    // AUTH=firebase: Firebase sign-in and Cloud Messaging (README, "Firebase").
    await FirebaseConfig.init();
    FirebaseMessaging.onBackgroundMessage(fcmBackgroundMessage);
    auth = FirebaseAuthService();
    notifications = SystemNotifications();
    await notifications.init();
    push = FcmPushReceiver();
  }

  final shortcuts = AppShortcuts();
  await shortcuts.init();

  runApp(ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue(installId),
      qrScannerBuilderProvider.overrideWithValue(mobileQrScanner),
      if (push != null) pushReceiverProvider.overrideWithValue(push),
      systemNotificationsProvider.overrideWithValue(notifications),
      appShortcutsProvider.overrideWithValue(shortcuts),
      if (const bool.fromEnvironment('CRITICAL_ALERTS') && Platform.isIOS) criticalAlertsProvider.overrideWithValue(requestCriticalPermission),
    ],
    child: const SconceApp(),
  ));
}
