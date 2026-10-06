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

/// Builds a [CustomTransitionPage] with a subtle fade + upward-slide entry.
///
/// The slide offset is intentionally small (0.04 → 0.0) so it feels polished
/// rather than cartoonish. Reduced-motion devices skip the slide entirely and
/// use a shorter fade-only transition.
CustomTransitionPage<T> _fadeSlide<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: Duration(milliseconds: reducedMotion ? 150 : 280),
    reverseTransitionDuration: Duration(milliseconds: reducedMotion ? 120 : 220),
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      if (reducedMotion) {
        return FadeTransition(opacity: curved, child: child);
      }
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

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
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const OnboardingPage()),
      ),
      GoRoute(
        path: '/sign-in',
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const SignInPage()),
      ),
      GoRoute(
        path: '/sign-up',
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const SignUpPage()),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const ForgotPasswordPage()),
      ),
      GoRoute(
        path: '/verify-otp',
        pageBuilder: (BuildContext context, GoRouterState state) {
          final Object? email = state.extra;
          // Reached only via push from forgot-password (carries the email).
          // Guard against a direct/cold navigation with no argument.
          final Widget page = email is String
              ? OtpVerificationPage(email: email)
              : const ForgotPasswordPage();
          return _fadeSlide(context: context, state: state, child: page);
        },
      ),
      GoRoute(
        path: '/reset-password',
        // Reached only after the OTP is verified (recovery session active).
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const ResetPasswordPage()),
      ),
      GoRoute(
        path: '/ai-chat',
        parentNavigatorKey: rootNavigatorKey,
        // An optional String `extra` is auto-sent as the first message (used by
        // the Home quick actions: create invoice / record expense / check-up).
        pageBuilder: (context, GoRouterState state) => _fadeSlide(
          context: context,
          state: state,
          child: AiChatPage(initialPrompt: state.extra is String ? state.extra as String : null),
        ),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const NotificationsPage()),
      ),
      // Deep-link target for push-notification taps that carry an invoice_id.
      // Allows PushService to navigate here directly from a cold-start or
      // background-tap without going through the notifications inbox list.
      GoRoute(
        path: '/invoice/:id',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, GoRouterState state) => _fadeSlide(
          context: context,
          state: state,
          child: InvoiceDetailPage(invoiceId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const ProfilePage()),
      ),
      GoRoute(
        // A go_router route (not an imperative push) so deleting the account
        // flips auth state and the redirect replaces the whole stack cleanly.
        path: '/account',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlide(context: context, state: state, child: const AccountPage()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state,
            StatefulNavigationShell shell) {
          return AppShell(navigationShell: shell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) =>
                    _fadeSlide(context: context, state: state, child: const HomePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/invoices',
                pageBuilder: (context, state) =>
                    _fadeSlide(context: context, state: state, child: const InvoicesListPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/reports',
                pageBuilder: (context, state) =>
                    _fadeSlide(context: context, state: state, child: const ReportsPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/more',
                pageBuilder: (context, state) =>
                    _fadeSlide(context: context, state: state, child: const MorePage()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
