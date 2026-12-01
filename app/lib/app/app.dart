import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../features/lock/app_lock.dart';
import '../features/lock/lock_screens.dart';
import '../features/home/shortcuts.dart';
import '../features/notifications/fcm_push.dart';
import '../features/notifications/notice_banner.dart';
import '../features/notifications/system_notice.dart';
import 'providers.dart';
import 'router.dart';

class SconceApp extends ConsumerStatefulWidget {
  const SconceApp({super.key});
  @override
  ConsumerState<SconceApp> createState() => _SconceAppState();
}

class _SconceAppState extends ConsumerState<SconceApp> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onHide: () => ref.read(appLockProvider.notifier).appHidden(),
    onShow: () => ref.read(appLockProvider.notifier).appShown(),
  );

  StreamSubscription<NotificationTarget>? _taps;
  StreamSubscription<ShortcutRequest>? _shortcuts;

  /// A quick action or widget tap waiting for the app lock to be passed.
  ShortcutRequest? _pending;

  @override
  void initState() {
    super.initState();
    _lifecycle; // start listening
    final notifications = ref.read(systemNotificationsProvider);
    if (notifications != null) {
      _taps = notifications.taps.listen(_openNotification);
      final first = notifications.launchedFrom;
      if (first != null) WidgetsBinding.instance.addPostFrameCallback((_) => _openNotification(first));
    }
    final shortcuts = ref.read(appShortcutsProvider);
    if (shortcuts != null) {
      _pending = shortcuts.launchedWith;
      _shortcuts = shortcuts.requests.listen((r) {
        _pending = r;
        _runPending();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _runPending());
    }
  }

  /// Runs a quick action or widget request, but only when signed in and unlocked.
  Future<void> _runPending() async {
    final r = _pending;
    if (r == null || !mounted) return;
    final lock = ref.read(appLockProvider);
    if (!lock.hasValue || (lock.value?.locked ?? true) || ref.read(authUserProvider).value == null) return;
    _pending = null;
    final router = ref.read(routerProvider);
    try {
      final hubs = await ref.read(myHubsProvider.future);
      if (hubs.isEmpty || r.action == 'open') return;
      final hub = hubs.first;
      final client = await ref.read(hubClientProvider(hub.hubId).future);
      if (r.action == 'mode' && r.mode != null) {
        if (hub.role == 'viewer') {
          openFromOutside(router, '/home');
          return;
        }
        await client.setMode(r.mode!);
        openFromOutside(router, '/home');
      } else if (r.action == 'last-event') {
        final last = (await client.events(limit: 1)).items.firstOrNull;
        openFromOutside(router, last == null ? '/events' : '/event/${hub.hubId}/${last.id}');
      }
    } catch (_) {
      // The home screen shows the hub's state; nothing else to do.
    }
  }

  /// A notification button (Switch to Away, Snooze) waiting for the app lock to be passed.
  NotificationTarget? _pendingAction;

  bool get _unlocked {
    final lock = ref.read(appLockProvider);
    return lock.hasValue && !(lock.value?.locked ?? true) && ref.read(authUserProvider).value != null;
  }

  /// A tapped notification: open its screen (under the lock, if the app is locked). Its buttons
  /// change things at home, so like shortcuts they run only once the lock is passed.
  Future<void> _openNotification(NotificationTarget t) async {
    if ((t.action == 'away' && t.hubId != null) || (t.action == 'snooze' && t.hubId != null && t.cameraId != null)) {
      _pendingAction = t;
      await _runPendingAction();
      return;
    }
    openFromOutside(ref.read(routerProvider), t.destination);
  }

  Future<void> _runPendingAction() async {
    final t = _pendingAction;
    if (t == null || !mounted || !_unlocked) return;
    _pendingAction = null;
    try {
      final c = await ref.read(hubClientProvider(t.hubId!).future);
      if (t.action == 'snooze') {
        await c.snooze(t.cameraId!, 30);
        return;
      }
      // Viewers cannot change the mode: just show them the home.
      final hubs = await ref.read(myHubsProvider.future);
      final role = hubs.where((h) => h.hubId == t.hubId).firstOrNull?.role ?? 'viewer';
      if (role != 'viewer') await c.setMode('away');
    } catch (_) {
      // The screens show the hub's real state; the person can do it there.
    }
    openFromOutside(ref.read(routerProvider), '/home');
  }

  @override
  void dispose() {
    _taps?.cancel();
    _shortcuts?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(appLockProvider).value?.locked ?? false;
    // A shortcut that arrived while locked runs as soon as the lock is passed.
    ref.listen(appLockProvider, (_, next) {
      if (next.value?.locked == false) {
        _runPending();
        _runPendingAction();
      }
    });
    return MaterialApp.router(
      // The lock covers whatever screen is underneath, so the person lands where they were going.
      builder: (context, child) => Stack(children: [
        ?child,
        // Alerts show over every screen, but never over the lock.
        if (!locked) const Positioned(top: 0, left: 0, right: 0, child: NoticeBanner()),
        if (locked) const Positioned.fill(child: LockScreen()),
      ]),
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (c) => AppLocalizations.of(c).appName,
      theme: lightTheme,
      darkTheme: darkTheme,
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
