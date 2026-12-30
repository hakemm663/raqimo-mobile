import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/push/notification_route.dart' show approveExtra;
import '../../core/router/page_transition.dart';
import '../approvals/presentation/pages/waiting_page.dart';
import '../billing/presentation/pages/subscription_page.dart';
import '../business_profile/presentation/pages/business_profile_page.dart';
import '../live/presentation/pages/live_page.dart';
import '../reports/presentation/pages/reports_page.dart';
import '../workflows/presentation/pages/flow_run_page.dart';
import '../workflows/presentation/pages/workflows_page.dart';

/// Full-screen routes of the Owner features. They open above the tab bar, and
/// the router's sign-in and business checks already cover them.
final List<RouteBase> ownerRoutes = <RouteBase>[
  GoRoute(
    path: '/waiting',
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
        context: context,
        state: state,
        child: WaitingPage(cardId: state.uri.queryParameters['card'], approve: state.extra == approveExtra)),
  ),
  _page('/live', const LivePage()),
  _page('/workflows', const WorkflowsPage()),
  GoRoute(
    path: '/workflows/runs/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: FlowRunPage(id: state.pathParameters['id']!)),
  ),
  _page('/reports', const ReportsPage()),
  _page('/business-profile', const BusinessProfilePage()),
  _page('/subscription', const SubscriptionPage()),
];

GoRoute _page(String path, Widget child) => GoRoute(
      path: path,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          fadeSlidePage(context: context, state: state, child: child),
    );
