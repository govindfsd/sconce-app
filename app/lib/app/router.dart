import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/auth_screens.dart';
import '../features/alerts/camera_alerts_screen.dart';
import '../features/alerts/modes_screen.dart';
import '../features/alerts/notification_settings_screen.dart';
import '../features/events/event_detail_screen.dart';
import '../features/events/events_screen.dart';
import '../features/events/storage_screen.dart';
import '../features/home/home_screen.dart';
import '../features/live/live_screen.dart';
import '../features/onboarding/camera_setup_screen.dart';
import '../features/onboarding/hub_setup_screen.dart';
import '../l10n/gen/app_localizations.dart';
import '../features/settings/settings_screen.dart';
import '../features/sharing/people_screen.dart';
import 'providers.dart';

/// Bridges the sign-in stream to go_router so redirects re-run when it changes.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen(authUserProvider, (_, _) => notifyListeners());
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
        builder: (_, st) => CameraAlertsScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!),
      ),
      GoRoute(
        path: '/settings/camera/:hubId/:cameraId/schedule',
        builder: (_, st) => ScheduleScreen(hubId: st.pathParameters['hubId']!, cameraId: st.pathParameters['cameraId']!),
      ),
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
