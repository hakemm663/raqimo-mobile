import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_chat/presentation/pages/ai_chat_page.dart';
import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/crm/presentation/pages/deals_page.dart';
import '../../features/social/presentation/pages/inbox_page.dart';
import '../../features/crm/sell_routes.dart';
import '../../features/deliveries/presentation/pages/deliveries_page.dart';
import '../../features/home/owner_routes.dart';
import '../../features/invoices/money_routes.dart';
import '../../features/invoices/presentation/pages/invoice_detail_page.dart';
import '../../features/invoices/presentation/pages/sales_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/pos/presentation/pages/cashier_page.dart';
import '../../features/profile/presentation/pages/account_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/tasks/presentation/pages/tasks_page.dart';
import '../../features/workspace/people_routes.dart';
import '../../features/workspace/presentation/pages/role_home.dart';
import '../business/business_context.dart';
import '../business/presentation/business_gate_page.dart';
import '../shell/app_shell.dart';
import '../shell/app_tabs.dart';
import '../shell/hub_page.dart';
import '../ui/rq_gallery_page.dart';
import 'go_router_refresh_stream.dart';
import '../ui/rq_sky.dart';
import '../../features/settings/settings_routes.dart';
import 'outside_link.dart';
import 'page_transition.dart';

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
/// - Signed in, business not resolved -> /start (loading / retry / create)
/// - Signed in -> away from splash/onboarding/auth screens, into the
///   home shell
GoRouter buildAppRouter(
    {required AuthCubit authCubit,
    required BusinessContextCubit businessContext,
    required bool Function() onboardingSeen,
    void Function(Uri link)? onLink}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    // The gate leaves a signed-out person on '/sign-in', so a first start must
    // not begin there.
    initialLocation: onboardingSeen() ? '/sign-in' : '/onboarding',
    refreshListenable: Listenable.merge(<Listenable>[
      GoRouterRefreshStream(authCubit.stream),
      GoRouterRefreshStream(businessContext.stream),
    ]),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState authState = authCubit.state;
      final String location = state.matchedLocation;
      if (kDebugMode && location == '/debug/gallery') return null;
      final bool onAuthRoute = _authRoutes.contains(location);

      // Session still resolving: don't move. The native splash
      // (flutter_native_splash, preserved in main() and removed once auth
      // resolves) is still covering the screen, so whatever route sits
      // underneath is invisible and gets corrected the moment state lands.
      if (authState is AuthInitial) {
        return null;
      }

      // A file from another app is not a page; SharedInbox opens it.
      if (state.uri.isScheme('file')) return '/home';

      // Nor is an address of the website. It is kept and opens once somebody is
      // signed in; until then the rules below say what is on the screen.
      if (pageForLink(state.uri, isManager: true) != null) {
        onLink?.call(state.uri);
        return '/home';
      }

      if (authState is Unauthenticated) {
        if (onAuthRoute) return null;
        if (location == '/onboarding') return null;
        return onboardingSeen() ? '/sign-in' : '/onboarding';
      }

      // Employees created with a temporary password must set their own first.
      if (authState is Authenticated && authState.user.mustChangePassword) {
        return location == '/reset-password' ? null : '/reset-password';
      }

      // Authenticated. During password recovery, verifying the OTP creates a
      // real session — keep the user on the OTP/reset screens until they set
      // the new password (or leave), instead of bouncing to /home.
      if (authCubit.inPasswordRecovery && (location == '/verify-otp' || location == '/reset-password')) {
        return null;
      }

      // The one business gate: nothing that calls the API is built until the
      // active business is known.
      if (businessContext.state is! BusinessContextLoaded) {
        return location == '/start' ? null : '/start';
      }
      if (onAuthRoute || location == '/onboarding' || location == '/start') {
        return '/home';
      }
      return null;
    },
    routes: <RouteBase>[
      if (kDebugMode)
        GoRoute(
          path: '/debug/gallery',
          builder: (_, __) => const RqGalleryPage(),
        ),
      GoRoute(
        path: '/start',
        pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: const BusinessGatePage()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: const OnboardingPage()),
      ),
      GoRoute(
        path: '/sign-in',
        pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: const SignInPage()),
      ),
      GoRoute(
        path: '/sign-up',
        pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: const SignUpPage()),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) =>
            fadeSlidePage(context: context, state: state, child: const ForgotPasswordPage()),
      ),
      GoRoute(
        path: '/verify-otp',
        pageBuilder: (BuildContext context, GoRouterState state) {
          final Object? email = state.extra;
          // Reached only via push from forgot-password (carries the email).
          // Guard against a direct/cold navigation with no argument.
          final Widget page = email is String ? OtpVerificationPage(email: email) : const ForgotPasswordPage();
          return fadeSlidePage(context: context, state: state, child: page);
        },
      ),
      GoRoute(
        path: '/reset-password',
        // Reached only after the OTP is verified (recovery session active).
        pageBuilder: (context, state) =>
            fadeSlidePage(context: context, state: state, child: const ResetPasswordPage()),
      ),
      GoRoute(
        path: '/ai-chat',
        parentNavigatorKey: rootNavigatorKey,
        // An optional String `extra` is auto-sent as the first message (used by
        // the Home quick actions: create invoice / record expense / check-up).
        pageBuilder: (context, GoRouterState state) => fadeSlidePage(
          context: context,
          state: state,
          child: AiChatPage(initialPrompt: state.extra is String ? state.extra as String : null),
        ),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) =>
            fadeSlidePage(context: context, state: state, child: const NotificationsPage()),
      ),
      // Deep-link target for push-notification taps that carry an invoice_id.
      // Allows PushService to navigate here directly from a cold-start or
      // background-tap without going through the notifications inbox list.
      GoRoute(
        path: '/invoice/:id',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, GoRouterState state) => fadeSlidePage(
          context: context,
          state: state,
          child: InvoiceDetailPage(invoiceId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: const ProfilePage()),
      ),
      GoRoute(
        // A go_router route (not an imperative push) so deleting the account
        // flips auth state and the redirect replaces the whole stack cleanly.
        path: '/account',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: const AccountPage()),
      ),
      ...ownerRoutes,
      ...moneyRoutes,
      ...peopleRoutes,
      ...sellRoutes,
      ...settingsRoutes,
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state, StatefulNavigationShell shell) {
          return RqSky(child: AppShell(navigationShell: shell));
        },
        // One branch per [AppTab], in its order. The shell shows each person
        // only their own.
        branches: <StatefulShellBranch>[
          for (final AppTab tab in AppTab.values)
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: tab.path,
                  pageBuilder: (context, state) => fadeSlidePage(context: context, state: state, child: _tabPage(tab)),
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

Widget _tabPage(AppTab tab) => switch (tab) {
      AppTab.home => const RoleHome(),
      AppTab.sales => const SalesPage(),
      AppTab.work => const HubPage.work(),
      AppTab.sell => const CashierPage(),
      AppTab.messages => const InboxPage(),
      AppTab.deals => const DealsPage(),
      AppTab.deliveries => const DeliveriesPage(mine: true),
      AppTab.tasks => const TasksPage(),
      AppTab.attendance => const AttendancePage(),
      AppTab.more => const HubPage.more(),
      // Another business gets another chat.
      AppTab.ai => Builder(
          builder: (BuildContext context) => AiChatPage(
              key: ValueKey<String?>(BlocProvider.of<BusinessContextCubit>(context, listen: true).businessId))),
    };
