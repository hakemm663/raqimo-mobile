import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_shell.dart';
import '../../features/ai_chat/presentation/pages/ai_chat_page.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/invoices/presentation/pages/invoices_list_page.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';

import 'go_router_refresh_stream.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

const List<String> _authRoutes = <String>[
  '/sign-in',
  '/sign-up',
  '/forgot-password'
];

/// Builds the app's route tree, gated on [authCubit]'s session state.
///
/// Redirect rules:
/// - Session unknown (still checking) -> /loading (behind the native splash)
/// - Signed out -> /onboarding once, then /sign-in or /sign-up (never
///   back to onboarding after it's been seen)
/// - Signed in -> away from loading/onboarding/auth screens, into the
///   home shell
GoRouter buildAppRouter(
    {required AuthCubit authCubit, required bool onboardingSeen}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/loading',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState authState = authCubit.state;
      final String location = state.matchedLocation;
      final bool onAuthRoute = _authRoutes.contains(location);
      final bool onLoadingOrOnboarding =
          location == '/loading' || location == '/onboarding';

      if (authState is AuthInitial) {
        return location == '/loading' ? null : '/loading';
      }

      if (authState is Unauthenticated) {
        if (onAuthRoute) return null;
        if (location == '/onboarding') return null;
        return onboardingSeen ? '/sign-in' : '/onboarding';
      }

      // Authenticated.
      if (onAuthRoute || onLoadingOrOnboarding) return '/home';
      return null;
    },
    routes: <RouteBase>[
      // Hidden gate while the session resolves — sits behind the native splash
      // (preserved in main.dart, removed in app.dart), so it's never actually
      // seen. Replaces the old in-app SplashPage.
      GoRoute(path: '/loading', builder: (_, __) => const _LoadingScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
      GoRoute(path: '/sign-up', builder: (_, __) => const SignUpPage()),
      GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordPage()),
      GoRoute(
        path: '/ai-chat',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, __) => const AiChatPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state,
            StatefulNavigationShell shell) {
          return AppShell(navigationShell: shell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/home', builder: (_, __) => const DashboardPage())
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                  path: '/invoices',
                  builder: (_, __) => const InvoicesListPage()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                  path: '/reports', builder: (_, __) => const ReportsPage()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/more', builder: (_, __) => const MorePage()),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Minimal placeholder shown only while the session is resolving. It stays
/// hidden behind the preserved native splash, so it matches the splash's black
/// ground and carries no branding of its own.
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(backgroundColor: Color(0xFF000000));
  }
}
