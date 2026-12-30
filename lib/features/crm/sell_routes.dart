import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../accounts/presentation/pages/accounts_page.dart';
import '../channels/presentation/pages/ads_page.dart';
import '../channels/presentation/pages/channels_page.dart';
import '../../core/share/shared_inbox.dart';
import '../../core/router/page_transition.dart';
import '../orders/presentation/pages/new_order_page.dart';
import '../orders/presentation/pages/order_detail_page.dart';
import '../orders/presentation/pages/orders_page.dart';
import '../posts/presentation/pages/composer_page.dart';
import '../posts/presentation/pages/post_results_page.dart';
import '../posts/presentation/pages/posts_page.dart';
import '../pos/presentation/pages/cashier_page.dart';
import '../pos/presentation/pages/cashier_review_page.dart';
import 'presentation/pages/companies_page.dart';
import 'presentation/pages/company_page.dart';
import 'presentation/pages/deal_page.dart';
import 'presentation/pages/deals_page.dart';
import 'presentation/pages/follow_ups_page.dart';
import 'presentation/pages/leads_page.dart';
import 'presentation/pages/person_page.dart';
import '../social/presentation/pages/chat_page.dart';
import '../social/presentation/pages/inbox_page.dart';
import '../proposals/domain/entities/proposal.dart';
import '../proposals/presentation/pages/proposal_form_page.dart';
import '../proposals/presentation/pages/proposal_page.dart';
import '../proposals/presentation/pages/proposals_page.dart';
import '../orders/presentation/pages/kitchen_page.dart';
import '../purchasing/presentation/pages/purchase_order_page.dart';
import '../purchasing/presentation/pages/purchasing_page.dart';
import '../stock/presentation/pages/stock_page.dart';
import 'domain/entities/crm.dart';

/// Full-screen routes of the Sell features. They open above the tab bar, and
/// the router's sign-in and business checks already cover them.
final List<RouteBase> sellRoutes = <RouteBase>[
  GoRoute(
    path: CashierPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const CashierPage()),
  ),
  GoRoute(
    path: CashierReviewPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const CashierReviewPage()),
  ),
  GoRoute(
    path: StockPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const StockPage()),
  ),
  GoRoute(
    path: KitchenPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const KitchenPage()),
  ),
  GoRoute(
    path: '/purchasing',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const PurchasingPage()),
  ),
  GoRoute(
    path: '/purchasing/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: PurchaseOrderPage(orderId: state.pathParameters['id']!)),
  ),
  GoRoute(
    path: DealsPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const DealsPage()),
  ),
  GoRoute(
    path: '/deals/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: DealPage(dealId: state.pathParameters['id']!)),
  ),
  GoRoute(
    path: ProposalsPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const ProposalsPage()),
  ),
  // Before '/proposals/:id'. A deal or an old proposal fills the form in.
  GoRoute(
    path: ProposalFormPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
      context: context,
      state: state,
      child: ProposalFormPage(
        deal: state.extra is Deal ? state.extra! as Deal : null,
        proposal: state.extra is Proposal ? state.extra! as Proposal : null,
      ),
    ),
  ),
  GoRoute(
    path: '/proposals/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: ProposalPage(proposalId: state.pathParameters['id']!)),
  ),
  GoRoute(
    path: CompaniesPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const CompaniesPage()),
  ),
  GoRoute(
    path: '/companies/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: CompanyPage(companyId: state.pathParameters['id']!)),
  ),
  GoRoute(
    path: LeadsPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const LeadsPage()),
  ),
  GoRoute(
    path: FollowUpsPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const FollowUpsPage()),
  ),
  GoRoute(
    path: '/people/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: PersonPage(personId: state.pathParameters['id']!)),
  ),
  GoRoute(
    path: InboxPage.routeName,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const InboxPage()),
  ),
  GoRoute(
    path: '/messages/:id',
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
        context: context,
        state: state,
        child: ChatPage(
            chatId: state.pathParameters['id']!, reply: state.extra is String ? state.extra! as String : null)),
  ),
  GoRoute(
    path: '/channels',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const ChannelsPage()),
  ),
  GoRoute(
    path: '/accounts',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const AccountsPage()),
  ),
  GoRoute(
    path: '/ads',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const AdsPage()),
  ),
  GoRoute(
    path: '/posts',
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
      context: context,
      state: state,
      child: PostsPage(
        tab: PostsTab.values.asNameMap()[state.uri.queryParameters['tab']],
        commentId: state.uri.queryParameters['comment'],
        postId: state.uri.queryParameters['post'],
        reply: state.extra is String ? state.extra! as String : null,
        shared: state.extra is SharedFile ? state.extra! as SharedFile : null,
      ),
    ),
  ),
  GoRoute(
    path: '/posts/new',
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
      context: context,
      state: state,
      child: switch (state.extra) {
        final ComposerStart start => ComposerPage(start),
        _ => const PostsPage(),
      },
    ),
  ),
  GoRoute(
    path: '/posts/results',
    // Without the post it was opened from there is only the list.
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
      context: context,
      state: state,
      child: switch (state.extra) {
        final ShownPost shown => PostResultsPage(shown),
        _ => const PostsPage(tab: PostsTab.results),
      },
    ),
  ),
  GoRoute(
    path: '/orders',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const OrdersPage()),
  ),
  // Before '/orders/:id', which would read "new" as an id.
  GoRoute(
    path: '/orders/new',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const NewOrderPage()),
  ),
  GoRoute(
    path: '/orders/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: OrderDetailPage(orderId: state.pathParameters['id']!)),
  ),
];
