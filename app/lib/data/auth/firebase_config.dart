// The Firebase project's public app settings, passed at build time so nothing project-specific
// is in the repository: flutter run --dart-define-from-file=firebase.json (see README).
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const androidApiKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const iosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const iosClientId = String.fromEnvironment('FIREBASE_IOS_CLIENT_ID');
  static const iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID', defaultValue: 'dev.sconce.sconce');

  /// The "Web client ID" of the project's Google sign-in (Authentication → Google → Web SDK
  /// configuration). Android needs it to get an ID token Firebase accepts.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  /// What is missing for this platform, or empty when Firebase can start.
  static List<String> missing() {
    final ios = Platform.isIOS;
    return {
      'FIREBASE_PROJECT_ID': projectId,
      'FIREBASE_SENDER_ID': senderId,
      if (ios) 'FIREBASE_IOS_API_KEY': iosApiKey else 'FIREBASE_ANDROID_API_KEY': androidApiKey,
      if (ios) 'FIREBASE_IOS_APP_ID': iosAppId else 'FIREBASE_ANDROID_APP_ID': androidAppId,
    }.entries.where((e) => e.value.isEmpty).map((e) => e.key).toList();
  }

  static FirebaseOptions get options => Platform.isIOS
      ? const FirebaseOptions(
          apiKey: iosApiKey,
          appId: iosAppId,
          messagingSenderId: senderId,
          projectId: projectId,
          iosClientId: iosClientId,
          iosBundleId: iosBundleId,
        )
      : const FirebaseOptions(apiKey: androidApiKey, appId: androidAppId, messagingSenderId: senderId, projectId: projectId);

  /// Starts Firebase once per isolate (the app, and the background isolate that receives pushes).
  static Future<FirebaseApp> init() async {
    if (Firebase.apps.isNotEmpty) return Firebase.app();
    final m = missing();
    if (m.isNotEmpty) throw StateError('AUTH=firebase needs ${m.join(', ')}: see the README, "Firebase".');
    return Firebase.initializeApp(options: options);
  }
}
