import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/invoices/presentation/pages/invoice_detail_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';

import '../widgets/app_shell.dart';
import '../../features/ai_chat/presentation/pages/ai_chat_page.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/invoices/presentation/pages/invoices_list_page.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/account_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';

import 'go_router_refresh_stream.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

// All the pre-session screens. Kept together so a signed-out user can move
// freely between them (including the password-recovery sub-flow) without the
// redirect bouncing them to /sign-in, and so a freshly signed-in user is sent
// on to /home from any of them.
const List<String> _authRoutes = <String>[
  '/sign-in',
  '/sign-up',
  '/forgot-password',
  '/verify-otp',
  '/reset-password',
];

/// Builds the app's route tree, gated on [authCubit]'s session state.
///
/// Redirect rules:
/// - Session unknown (still checking) -> /splash
/// - Signed out -> /onboarding once, then /sign-in or /sign-up (never
///   back to onboarding after it's been seen)
/// - Signed in -> away from splash/onboarding/auth screens, into the
///   home shell
GoRouter buildAppRouter(
    {required AuthCubit authCubit, required bool onboardingSeen}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/sign-in',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState authState = authCubit.state;
      final String location = state.matchedLocation;
      final bool onAuthRoute = _authRoutes.contains(location);

      // Session still resolving: don't move. The native splash
      // (flutter_native_splash, preserved in main() and removed once auth
      // resolves) is still covering the screen, so whatever route sits
      // underneath is invisible and gets corrected the moment state lands.
      if (authState is AuthInitial) {
        return null;
      }

      if (authState is Unauthenticated) {
        if (onAuthRoute) return null;
        if (location == '/onboarding') return null;
        return onboardingSeen ? '/sign-in' : '/onboarding';
      }

      // Authenticated. During password recovery, verifying the OTP creates a
      // real session — keep the user on the OTP/reset screens until they set
      // the new password (or leave), instead of bouncing to /home.
      if (authCubit.inPasswordRecovery &&
          (location == '/verify-otp' || location == '/reset-password')) {
        return null;
      }
      if (onAuthRoute || location == '/onboarding') return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
      GoRoute(path: '/sign-up', builder: (_, __) => const SignUpPage()),
      GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordPage()),
      GoRoute(
        path: '/verify-otp',
        builder: (BuildContext context, GoRouterState state) {
          final Object? email = state.extra;
          // Reached only via push from forgot-password (carries the email).
          // Guard against a direct/cold navigation with no argument.
          if (email is! String) return const ForgotPasswordPage();
          return OtpVerificationPage(email: email);
        },
      ),
      GoRoute(
        path: '/reset-password',
        // Reached only after the OTP is verified (recovery session active).
        builder: (_, __) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: '/ai-chat',
        parentNavigatorKey: rootNavigatorKey,
        // An optional String `extra` is auto-sent as the first message (used by
        // the Home quick actions: create invoice / record expense / check-up).
        builder: (_, GoRouterState state) =>
            AiChatPage(initialPrompt: state.extra is String ? state.extra as String : null),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, __) => const NotificationsPage(),
      ),
      // Deep-link target for push-notification taps that carry an invoice_id.
      // Allows PushService to navigate here directly from a cold-start or
      // background-tap without going through the notifications inbox list.
      GoRoute(
        path: '/invoice/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, GoRouterState state) =>
            InvoiceDetailPage(invoiceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, __) => const ProfilePage(),
      ),
      GoRoute(
        // A go_router route (not an imperative push) so deleting the account
        // flips auth state and the redirect replaces the whole stack cleanly.
        path: '/account',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, __) => const AccountPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state,
            StatefulNavigationShell shell) {
          return AppShell(navigationShell: shell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/home', builder: (_, __) => const HomePage())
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
