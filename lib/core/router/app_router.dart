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
import '../../features/expenses/presentation/pages/expenses_page.dart';
import '../../features/invoices/presentation/pages/invoices_list_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'go_router_refresh_stream.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

const List<String> _authRoutes = <String>['/sign-in', '/sign-up', '/forgot-password'];

/// Builds the app's route tree, gated on [authCubit]'s session state.
///
/// Redirect rules:
/// - Session unknown (still checking) -> /splash
/// - Signed out -> /onboarding once, then /sign-in or /sign-up (never
///   back to onboarding after it's been seen)
/// - Signed in -> away from splash/onboarding/auth screens, into the
///   home shell
GoRouter buildAppRouter({required AuthCubit authCubit, required bool onboardingSeen}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState authState = authCubit.state;
      final String location = state.matchedLocation;
      final bool onAuthRoute = _authRoutes.contains(location);
      final bool onSplashOrOnboarding = location == '/splash' || location == '/onboarding';

      if (authState is AuthInitial) {
        return location == '/splash' ? null : '/splash';
      }

      if (authState is Unauthenticated) {
        if (onAuthRoute) return null;
        if (location == '/onboarding') return null;
        return onboardingSeen ? '/sign-in' : '/onboarding';
      }

      // Authenticated.
      if (onAuthRoute || onSplashOrOnboarding) return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
      GoRoute(path: '/sign-up', builder: (_, __) => const SignUpPage()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordPage()),
      GoRoute(
        path: '/ai-chat',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, __) => const AiChatPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state, StatefulNavigationShell shell) {
          return AppShell(navigationShell: shell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[GoRoute(path: '/home', builder: (_, __) => const DashboardPage())],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/invoices', builder: (_, __) => const InvoicesListPage()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/expenses', builder: (_, __) => const ExpensesPage()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
            ],
          ),
        ],
      ),
    ],
  );
}
