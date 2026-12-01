import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/auth_screens.dart';
import '../features/alerts/camera_alerts_screen.dart';
import '../features/alerts/modes_screen.dart';
import '../features/alerts/notification_settings_screen.dart';
import '../features/alerts/zones_screen.dart';
import '../features/settings/activity_screen.dart';
import '../features/settings/messages_screen.dart';
import '../features/settings/sim_usage_screen.dart';
import '../features/settings/sms_screen.dart';
import '../features/settings/auto_arm_screen.dart';
import '../features/live/grid_screen.dart';
import '../features/settings/backup_screen.dart';
import '../features/settings/updates_screen.dart';
import '../features/events/event_detail_screen.dart';
import '../features/events/events_screen.dart';
import '../features/events/storage_screen.dart';
import '../features/home/home_screen.dart';
import '../features/live/live_screen.dart';
import '../features/onboarding/camera_setup_screen.dart';
import '../features/onboarding/hub_setup_screen.dart';
import '../l10n/gen/app_localizations.dart';
import '../features/lock/app_lock.dart';
import '../features/lock/lock_screens.dart';
import '../features/settings/device_settings_screens.dart';
import '../features/settings/privacy_screens.dart';
import '../features/settings/profile_screen.dart';
import '../features/settings/security_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/sharing/people_screen.dart';
import 'providers.dart';

/// Bridges the sign-in stream to go_router so redirects re-run when it changes.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen(authUserProvider, (_, _) => notifyListeners());
    ref.listen(appLockProvider, (_, _) => notifyListeners());
  }
}

/// The bottom-bar tabs. They live inside the shell, so they are switched to (go), never pushed:
/// pushing one would stack a second shell with the same page key.
const tabPaths = {'/home', '/events', '/settings'};

/// Opens [path] from outside the screens (a notification, quick action or widget): tabs are
/// switched to, anything else is opened on top of the current screen.
void openFromOutside(GoRouter router, String path) {
  if (tabPaths.contains(Uri.parse(path).path)) {
    router.go(path);
  } else {
    unawaited(router.push(path));
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthListenable(ref);
  ref.onDispose(refresh.dispose);
  const publicPaths = {'/welcome', '/sign-in', '/sign-up', '/reset'};
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(authUserProvider).value;
      final here = state.matchedLocation;
      // An invite link is remembered even before signing in.
      if (here.startsWith('/i/')) return null;
      if (user == null) return publicPaths.contains(here) ? null : '/welcome';
      if (!user.emailVerified) return here == '/verify' ? null : '/verify';
      // First sign-in on this phone: offer to lock the app before anything else.
      final lock = ref.read(appLockProvider).value;
      if (lock != null && !lock.settings.asked && here != '/lock-setup') return '/lock-setup';
      if (publicPaths.contains(here) || here == '/verify') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const AuthFormScreen(signUp: false)),
      GoRoute(path: '/sign-up', builder: (_, _) => const AuthFormScreen(signUp: true)),
      GoRoute(path: '/reset', builder: (_, _) => const ResetPasswordScreen()),
      GoRoute(path: '/verify', builder: (_, _) => const VerifyEmailScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/events', builder: (_, _) => const EventsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen())]),
        ],
      ),
      GoRoute(path: '/settings/notifications/:hubId', builder: (_, st) => NotificationSettingsScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/people/:hubId', builder: (_, st) => PeopleScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/people/:hubId/invite', builder: (_, st) => InviteScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/i/:inviteId', builder: (_, st) => InviteLinkScreen(link: st.uri)),
      GoRoute(path: '/settings/modes/:hubId', builder: (_, st) => ModesScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(
        path: '/settings/camera/:hubId/:cameraId',
        builder: (_, st) => CameraSettingsScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!),
      ),
      GoRoute(
        path: '/settings/camera/:hubId/:cameraId/alerts',
        builder: (_, st) => CameraAlertsScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!),
      ),
      GoRoute(path: '/lock-setup', builder: (_, _) => const LockSetupScreen()),
      GoRoute(path: '/settings/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/settings/security', builder: (_, _) => const SecurityScreen()),
      GoRoute(path: '/settings/security/pin', builder: (_, _) => const ChangePinScreen()),
      GoRoute(path: '/settings/security/password', builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(path: '/settings/privacy', builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: '/settings/delete-account', builder: (_, _) => const DeleteAccountScreen()),
      GoRoute(path: '/settings/hub/:hubId', builder: (_, st) => HubSettingsScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/hub-status/:hubId', builder: (_, st) => HubStatusScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(
        path: '/settings/camera/:hubId/:cameraId/schedule',
        builder: (_, st) => ScheduleScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!),
      ),
      GoRoute(
        path: '/settings/camera/:hubId/:cameraId/zones',
        builder: (_, st) => ZonesScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!),
      ),
      GoRoute(path: '/settings/backup/:hubId', builder: (_, st) => BackupScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/grid/:hubId', builder: (_, st) => GridScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/auto-arm/:hubId', builder: (_, st) => AutoArmScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/sms/:hubId', builder: (_, st) => SmsScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/updates/:hubId', builder: (_, st) => UpdatesScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/sim/:hubId', builder: (_, st) => SimUsageScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/activity/:hubId', builder: (_, st) => ActivityScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/settings/messages/:hubId', builder: (_, st) => MessagesScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/event/:hubId/:eventId', builder: (_, st) => EventDetailScreen(hubId: st.pathParameters['hubId']!, eventId: st.pathParameters['eventId']!)),
      GoRoute(path: '/storage/:hubId', builder: (_, st) => StorageScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/add-hub', builder: (_, _) => const HubSetupScreen()),
      GoRoute(path: '/add-camera/:hubId', builder: (_, st) => CameraSetupScreen(hubId: st.pathParameters['hubId']!)),
      GoRoute(path: '/live/:hubId/:cameraId', builder: (_, st) => LiveScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!)),
    ],
  );
});

/// Bottom navigation for the everyday screens. Setup, live view and details sit above it.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l.navHome),
          NavigationDestination(icon: const Icon(Icons.event_note_outlined), selectedIcon: const Icon(Icons.event_note), label: l.navEvents),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: l.navSettings),
        ],
      ),
    );
  }
}
