import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../features/lock/app_lock.dart';
import '../features/lock/lock_screens.dart';
import '../features/notifications/notice_banner.dart';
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

  @override
  void initState() {
    super.initState();
    _lifecycle; // start listening
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(appLockProvider).value?.locked ?? false;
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
