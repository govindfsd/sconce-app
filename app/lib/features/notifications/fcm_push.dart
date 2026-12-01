// Firebase Cloud Messaging (AUTH=firebase): pushes reach the app as data messages, which the
// phone decrypts and turns into its own notification (docs/api-contract.md section 7.3).
//
// * App open: the in-app banner (NoticeController), as in development.
// * App in the background or closed (Android): [fcmBackgroundMessage] runs in a separate
//   isolate, decrypts with the home key saved on this phone and shows a system notification
//   with the picture, View live and Snooze.
// * iPhone: the system shows the relay's plain "New activity at home"; decrypting there needs a
//   notification service extension (Xcode), not built yet.
import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show Locale;

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../app/providers.dart';
import '../../data/auth/firebase_auth_service.dart';
import '../../data/auth/firebase_config.dart';
import '../../data/relay/relay_api.dart';
import '../../data/storage/secure_store.dart';
import '../../l10n/gen/app_localizations.dart';
import 'push.dart';
import 'system_notice.dart';

Map<String, String> _strings(Map<String, dynamic> data) => data.map((k, v) => MapEntry(k, '$v'));

class FcmPushReceiver implements PushReceiver {
  FirebaseMessaging get _m => FirebaseMessaging.instance;

  @override
  Stream<Map<String, String>> get messages => FirebaseMessaging.onMessage.map((m) => _strings(m.data));

  @override
  void start() {}

  @override
  Future<void> stop() async {}

  @override
  Future<String> token(String installId) async {
    // Turned off in the manifest until someone signs in (no token, no data, before that).
    await _m.setAutoInitEnabled(true);
    // The registration token the relay sends to (FCM HTTP v1 `message.token`). The newer
    // register()/onRegistered hands out an installation ID instead; switch together with the relay.
    // ignore: deprecated_member_use
    return await _m.getToken() ?? (throw StateError('no push token yet'));
  }

  @override
  // ignore: deprecated_member_use
  Stream<void> get tokenChanges => _m.onTokenRefresh.map((_) {});
}

/// Shows notifications and reports taps on them.
class SystemNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<NotificationTarget>.broadcast();

  /// Taps while the app is running.
  Stream<NotificationTarget> get taps => _taps.stream;

  /// The tap that started the app, if any.
  NotificationTarget? launchedFrom;

  /// In the app. [AppLocalizations] names the Android channels.
  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked by the app at the right moment (after the first camera), not here.
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ),
      onDidReceiveNotificationResponse: (r) {
        final t = NotificationTarget.parse(r.payload, action: r.actionId);
        if (t != null) _taps.add(t);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final r = launch!.notificationResponse;
      launchedFrom = NotificationTarget.parse(r?.payload, action: r?.actionId);
    }
  }

  /// In the background isolate: showing only.
  Future<void> initForShowing() => _plugin.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));

  Future<void> show(SystemNoticeContent c, AppLocalizations l) async {
    final alerts = c.channel == NoticeChannel.alerts;
    final picture = c.image == null ? null : ByteArrayAndroidBitmap(c.image!);
    await _plugin.show(
      id: c.id,
      title: c.title,
      body: c.body,
      payload: c.payload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          alerts ? 'alerts' : 'hub',
          alerts ? l.channelAlerts : l.channelHub,
          channelDescription: alerts ? l.channelAlertsDescription : l.channelHubDescription,
          importance: alerts ? Importance.high : Importance.defaultImportance,
          priority: alerts ? Priority.high : Priority.defaultPriority,
          category: alerts ? AndroidNotificationCategory.event : AndroidNotificationCategory.status,
          largeIcon: picture,
          styleInformation: picture == null ? null : BigPictureStyleInformation(picture, hideExpandedLargeIcon: true),
          actions: c.actions
              ? [
                  // Both open the app: live view needs it, and snoozing needs the hub connection.
                  AndroidNotificationAction('live', l.noticeViewLive, showsUserInterface: true),
                  AndroidNotificationAction('snooze', l.noticeSnooze, showsUserInterface: true),
                ]
              : c.awayAction
                  ? [AndroidNotificationAction('away', l.noticeSwitchAway, showsUserInterface: true)]
                  : null,
        ),
      ),
    );
  }
}

/// The phone's language if the app has it, else English.
Future<AppLocalizations> _localizations() async {
  final code = Platform.localeName.split(RegExp('[_-]')).first;
  final locale = AppLocalizations.supportedLocales.firstWhere((l) => l.languageCode == code, orElse: () => const Locale('en'));
  final l = lookupAppLocalizations(locale);
  await initializeDateFormatting(l.localeName);
  return l;
}

/// Runs for each push while the app is in the background or closed (its own isolate).
@pragma('vm:entry-point')
Future<void> fcmBackgroundMessage(RemoteMessage message) async {
  // iPhone shows the relay's plain alert itself; a second, local one would double it.
  if (Platform.isIOS) return;
  await FirebaseConfig.init();
  // Signed out on this phone: show nothing (the relay is told, but a push can still be in flight).
  if (fb.FirebaseAuth.instance.currentUser == null) return;
  final data = _strings(message.data);
  final relay = RelayApi(baseUrl: AppConfig.fromEnvironment().relayUrl, auth: FirebaseAuthService());
  Notice? notice;
  try {
    // Only keys already saved on this phone: the hub is not contacted from here.
    final keys = HomeKeys(DeviceSecureStore(), (_) async => throw StateError('not fetched in the background'));
    notice = await decodePush(data, keys: keys, blob: relay.blob).timeout(const Duration(seconds: 8));
  } catch (_) {
    notice = null;
  } finally {
    relay.close();
  }
  final l = await _localizations();
  final notifications = SystemNotifications();
  await notifications.initForShowing();
  await notifications.show(systemNoticeContent(notice, l, data: data), l);
}

/// iPhone critical alerts (Phase 3): asks iOS for permission and says whether it was given.
/// Null (no switch shown) unless the app was built with CRITICAL_ALERTS=true after Apple granted
/// the entitlement (docs/apple-critical-alerts.md).
final criticalAlertsProvider = Provider<Future<bool> Function()?>((ref) => null);

Future<bool> requestCriticalPermission() async {
  final ios = FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
  return await ios?.requestPermissions(alert: true, badge: true, sound: true, critical: true) ?? false;
}

/// Set in main.dart when Firebase is on; null in development and tests.
final systemNotificationsProvider = Provider<SystemNotifications?>((ref) => null);
