import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_session_provider.dart';
import '../../features/auth/presentation/auth_landing_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/dossiers/presentation/dossiers_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/orientation/domain/orientation_models.dart';
import '../../features/orientation/presentation/onboarding_profile_screen.dart';
import '../../features/orientation/presentation/orientation_result_screen.dart';
import '../../features/orientation/presentation/orientation_test_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../theme/horizon_colors.dart';
import '../widgets/horizon_bottom_nav.dart';

class _AuthRouterRefreshListenable extends ChangeNotifier {
  _AuthRouterRefreshListenable(Ref ref) {
    _sub = ref.listen<AuthSessionState>(
      authSessionProvider,
      (_, _) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AuthSessionState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _AuthRouterRefreshListenable(ref);
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final status = ref.read(authSessionProvider).status;
      final location = state.matchedLocation;

      if (status == AuthStatus.unknown) {
        return location == '/splash' ? null : '/splash';
      }
      if (status == AuthStatus.unauthenticated) {
        return location.startsWith('/auth') ? null : '/auth';
      }
      if (location == '/splash' || location.startsWith('/auth')) {
        return '/home';
      }
      if (location == '/orientation/result' && state.extra is! OrientationSessionResult) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthLandingScreen(),
        routes: [
          GoRoute(
            path: 'login',
            builder: (context, state) => LoginScreen(
              initialIdentifier: state.uri.queryParameters['email'],
            ),
          ),
          GoRoute(
            path: 'register',
            builder: (context, state) => const RegisterScreen(),
          ),
          GoRoute(
            path: 'verify-email',
            builder: (context, state) => VerifyEmailScreen(
              initialEmail: state.uri.queryParameters['email'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/orientation/onboarding',
        builder: (context, state) => const OnboardingProfileScreen(),
      ),
      GoRoute(
        path: '/orientation/test',
        builder: (context, state) => const OrientationTestScreen(),
      ),
      GoRoute(
        path: '/orientation/result',
        builder: (context, state) => OrientationResultScreen(
          result: state.extra! as OrientationSessionResult,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _MainShellScaffold(
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                builder: (context, state) => const ChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dossiers',
                builder: (context, state) => const DossiersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: ShapeDecoration(
                color: HorizonColors.surface,
                shape: ContinuousRectangleBorder(
                  borderRadius: BorderRadius.circular(36),
                  side: const BorderSide(color: HorizonColors.cardBorder),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x1400236F),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/icon_tchadelan.png',
                width: 76,
                height: 76,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 14),
            Image.asset(
              'assets/images/logo_tchadelan.png',
              height: 34,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: HorizonColors.primary),
          ],
        ),
      ),
    );
  }
}

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: HorizonBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
