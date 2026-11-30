import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/auth_screens.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/camera_setup_screen.dart';
import '../features/onboarding/hub_setup_screen.dart';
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
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/add-hub', builder: (_, _) => const HubSetupScreen()),
      GoRoute(path: '/add-camera/:hubId', builder: (_, st) => CameraSetupScreen(hubId: st.pathParameters['hubId']!)),
      // Built next: live view.
      GoRoute(path: '/live/:hubId/:cameraId', builder: (_, _) => const _NotBuiltYet('Live view')),
    ],
  );
});

/// Development placeholder for screens that are not built yet. Not shipped.
class _NotBuiltYet extends StatelessWidget {
  const _NotBuiltYet(this.name);
  final String name;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(name)),
        body: const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('This screen is being built.'))),
      );
}
