import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/approvals/presentation/cubit/waiting_cubit.dart';
import '../../features/workspace/domain/entities/workspace_entities.dart';
import '../../features/workspace/presentation/cubit/workspace_cubits.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../ui/ui.dart';
import 'rq_brand_bar.dart';
import '../utils/money_formatter.dart';
import 'app_tabs.dart';

/// One destination in a hub. [module] hides it from people without access;
/// null means everyone. [count] is a counter from GET /workspace/today.
typedef HubLink = ({
  IconData icon,
  String title,
  String path,
  String? module,
  String? count,
});

/// Destinations that belong together, under one heading.
typedef HubGroup = ({String title, List<HubLink> links});

/// A tab that is a grouped list of destinations: Work and More.
class HubPage extends StatelessWidget {
  const HubPage.work({super.key}) : _kind = _Hub.work;
  const HubPage.more({super.key}) : _kind = _Hub.more;

  final _Hub _kind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final OsState<WorkspaceSnapshot> state = context.watch<WorkspaceCubit>().state;
    if (state is! OsLoaded<WorkspaceSnapshot>) return const Scaffold();
    final WorkspaceSnapshot data = state.data;
    final TodayCounters today = TodayCounters(<String, int>{
      ...data.today.values,
      'waitingAnswers': context.select((WaitingCubit c) => c.count),
    });

    final List<HubGroup> groups = <HubGroup>[
      for (final HubGroup group in _groups(l, data.access))
        (
          title: group.title,
          links: <HubLink>[
            for (final HubLink link in group.links)
              if (link.module == null || data.access.showsTab(link.module!)) link,
          ],
        ),
    ]..removeWhere((HubGroup g) => g.links.isEmpty);

    return Scaffold(
      appBar: RqBrandBar(
        title: switch (_kind) {
          _Hub.work => l.navWork,
          _Hub.more => l.navMore,
        },
      ),
      body: RqRefresh(
        onRefresh: () => context.read<WorkspaceCubit>().load(quiet: true),
        child: ListView(
          padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
          children: <Widget>[
            for (final HubGroup group in groups)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: _Group(group, today: today),
              ),
          ],
        ),
      ),
    );
  }

  List<HubGroup> _groups(AppLocalizations l, WorkspaceAccess access) => switch (_kind) {
        _Hub.work => <HubGroup>[
            (
              title: l.hubGroupAnswers,
              links: <HubLink>[
                (icon: Icons.rule_rounded, title: l.waitTitle, path: '/waiting', module: null, count: 'waitingAnswers'),
                if (access.managesWorkflows) ...<HubLink>[
                  (icon: Icons.sensors_rounded, title: l.liveTitle, path: '/live', module: null, count: null),
                  (
                    icon: Icons.account_tree_outlined,
                    title: l.flowTitle,
                    path: '/workflows',
                    module: null,
                    count: null
                  ),
                ],
              ]
            ),
            (
              title: l.hubGroupCustomers,
              links: <HubLink>[
                if (access.seesChats)
                  (
                    icon: Icons.forum_outlined,
                    title: l.chatTitle,
                    path: '/messages',
                    module: null,
                    count: 'waitingChats'
                  ),
                if (access.seesPosts)
                  (icon: Icons.mode_comment_outlined, title: l.postsTitle, path: '/posts', module: null, count: null),
                if (access.seesAds)
                  (icon: Icons.campaign_outlined, title: l.adsTitle, path: '/ads', module: null, count: null),
                if (access.isManager)
                  (icon: Icons.hub_outlined, title: l.chanTitle, path: '/channels', module: null, count: null),
                (icon: Icons.handshake_outlined, title: l.crmDeals, path: '/deals', module: 'crm', count: null),
                (
                  icon: Icons.request_quote_outlined,
                  title: l.propTitle,
                  path: '/proposals',
                  module: 'proposals',
                  count: null
                ),
                (
                  icon: Icons.event_repeat_outlined,
                  title: l.crmFollowUps,
                  path: '/follow-ups',
                  module: 'crm',
                  count: 'followUpsDue'
                ),
                (icon: Icons.person_add_alt_outlined, title: l.crmLeads, path: '/leads', module: 'crm', count: null),
                (icon: Icons.apartment_rounded, title: l.coTitle, path: '/companies', module: 'crm', count: null),
              ]
            ),
            (
              title: l.hubGroupStore,
              links: <HubLink>[
                if (access.reviewsTill)
                  (
                    icon: Icons.point_of_sale_outlined,
                    title: l.counterTitle,
                    path: '/pos/review',
                    module: null,
                    count: null
                  ),
                (
                  icon: Icons.soup_kitchen_outlined,
                  title: l.kitTitle,
                  path: '/kitchen',
                  module: 'kitchen',
                  count: null
                ),
                (
                  icon: Icons.shopping_bag_outlined,
                  title: l.ordersTitle,
                  path: '/orders',
                  module: 'orders',
                  count: 'ordersToFulfil'
                ),
                (
                  icon: Icons.warehouse_outlined,
                  title: l.stockTitle,
                  path: '/stock',
                  module: 'inventory',
                  count: 'lowStock'
                ),
                (
                  icon: Icons.add_shopping_cart_rounded,
                  title: l.buyTitle,
                  path: '/purchasing',
                  module: 'purchasing',
                  count: null
                ),
                (
                  icon: Icons.local_shipping_outlined,
                  title: l.navDeliveries,
                  path: '/deliveries',
                  module: 'deliveries',
                  count: 'activeDeliveries'
                ),
                (
                  icon: Icons.check_circle_outline_rounded,
                  title: l.navTasks,
                  path: '/tasks',
                  module: 'tasks',
                  count: 'myOpenTasks'
                ),
              ]
            ),
            (
              title: l.hubGroupTeam,
              links: <HubLink>[
                (
                  icon: Icons.schedule_rounded,
                  title: l.attendancePageTitle,
                  path: access.isManager ? '/attendance/manager' : '/attendance',
                  module: 'attendance',
                  count: 'pendingLeave'
                ),
                (icon: Icons.group_outlined, title: l.menuTeam, path: '/team', module: 'team', count: null),
              ]
            ),
          ],
        _Hub.more => <HubGroup>[
            // Employees have no Sales or Work tab, so what they may open that
            // is not one of their tabs is listed here.
            if (access.isEmployee)
              (
                title: l.hubGroupWork,
                links: <HubLink>[
                  if (access.seesPosts)
                    (icon: Icons.mode_comment_outlined, title: l.postsTitle, path: '/posts', module: null, count: null),
                  if (access.role == WorkRole.sales && !tabsFor(access).contains(AppTab.attendance))
                    (
                      icon: Icons.schedule_rounded,
                      title: l.attendancePageTitle,
                      path: '/attendance',
                      module: 'attendance',
                      count: null
                    ),
                  (
                    icon: Icons.request_quote_outlined,
                    title: l.propTitle,
                    path: '/proposals',
                    module: 'proposals',
                    count: null
                  ),
                  (
                    icon: Icons.event_repeat_outlined,
                    title: l.crmFollowUps,
                    path: '/follow-ups',
                    module: 'crm',
                    count: 'followUpsDue'
                  ),
                  (icon: Icons.person_add_alt_outlined, title: l.crmLeads, path: '/leads', module: 'crm', count: null),
                  (icon: Icons.apartment_rounded, title: l.coTitle, path: '/companies', module: 'crm', count: null),
                  // A cashier has it as a tab.
                  if (access.hasTill && !tabsFor(access).contains(AppTab.sell))
                    (
                      icon: Icons.point_of_sale_outlined,
                      title: l.posCashier,
                      path: '/pos/cashier',
                      module: null,
                      count: null
                    ),
                  (
                    icon: Icons.people_outline_rounded,
                    title: l.menuCustomers,
                    path: '/customers',
                    module: 'customers',
                    count: null
                  ),
                  (
                    icon: Icons.inventory_2_outlined,
                    title: l.menuProducts,
                    path: '/products',
                    module: 'products',
                    count: null
                  ),
                  (
                    icon: Icons.warehouse_outlined,
                    title: l.stockTitle,
                    path: '/stock',
                    module: 'inventory',
                    count: 'lowStock'
                  ),
                  (
                    icon: Icons.add_shopping_cart_rounded,
                    title: l.buyTitle,
                    path: '/purchasing',
                    module: 'purchasing',
                    count: null
                  ),
                  (
                    icon: Icons.soup_kitchen_outlined,
                    title: l.kitTitle,
                    path: '/kitchen',
                    module: 'kitchen',
                    count: null
                  ),
                  (
                    icon: Icons.shopping_bag_outlined,
                    title: l.ordersTitle,
                    path: '/orders',
                    module: 'orders',
                    count: 'ordersToFulfil'
                  ),
                  (
                    icon: Icons.receipt_long_outlined,
                    title: l.navInvoices,
                    path: '/invoices',
                    module: 'invoices',
                    count: null
                  ),
                ]
              ),
            (
              title: l.hubGroupMoney,
              links: <HubLink>[
                if (access.seesBooks)
                  (icon: Icons.balance_outlined, title: l.accTitle, path: '/accounts', module: null, count: null),
                (icon: Icons.insights_outlined, title: l.navReports, path: '/reports', module: 'reports', count: null),
                (
                  icon: Icons.payments_outlined,
                  title: l.menuExpenses,
                  path: '/expenses',
                  module: 'expenses',
                  count: null
                ),
                if (!tabsFor(access).contains(AppTab.ai))
                  (
                    icon: Icons.auto_awesome_outlined,
                    title: l.aiChatTitle,
                    path: '/ai-chat',
                    module: 'ai',
                    count: null
                  ),
              ]
            ),
            (
              title: access.isEmployee ? l.settingsYou : l.hubGroupBusiness,
              links: <HubLink>[
                if (access.isEmployee)
                  (icon: Icons.badge_outlined, title: l.moreMyFile, path: '/my-hr', module: null, count: null),
                (
                  icon: Icons.storefront_outlined,
                  title: l.menuBusinessProfile,
                  path: '/business-profile',
                  module: 'settings',
                  count: null
                ),
                (
                  icon: Icons.workspace_premium_outlined,
                  title: l.menuSubscription,
                  path: '/subscription',
                  module: 'settings',
                  count: null
                ),
                (icon: Icons.settings_outlined, title: l.moreSettings, path: '/profile', module: null, count: null),
              ]
            ),
          ],
      };
}

enum _Hub { work, more }

class _Group extends StatelessWidget {
  const _Group(this.group, {required this.today});

  final HubGroup group;
  final TodayCounters today;

  @override
  Widget build(BuildContext context) => RqGroup(title: group.title, children: <Widget>[
        for (final HubLink link in group.links)
          RqListRow(
            leading: RqIconTile(icon: link.icon, color: _tint(link.path)),
            title: link.title,
            trailingText: _count(link.count, AppLocalizations.of(context)!),
            onTap: () async {
              final WorkspaceCubit workspace = context.read<WorkspaceCubit>();
              await context.push(link.path);
              // What was done there changes the count here.
              if (link.count != null) await workspace.load(quiet: true);
            },
          ),
      ]);

  /// Colour by meaning: blue sales and money in, amber money out, teal people
  /// and time, green what is done or growing.
  static Color _tint(String path) => switch (path) {
        '/expenses' => AppColors.moneyOut,
        '/customers' ||
        '/leads' ||
        '/companies' ||
        '/follow-ups' ||
        '/attendance' ||
        '/attendance/manager' ||
        '/team' ||
        '/my-hr' =>
          AppColors.brandTeal,
        '/accounts' || '/reports' || '/tasks' || '/subscription' => AppColors.positive,
        _ => AppColors.brandBlue,
      };

  String? _count(String? key, AppLocalizations l) {
    final int n = key == null ? 0 : today[key] ?? 0;
    if (n == 0) return null;
    return switch (key) {
      'lowStock' => localDigits(l.hubLowStock(n)),
      'activeDeliveries' => localDigits(l.hubActive(n)),
      'pendingLeave' => localDigits(l.hubToDecide(n)),
      'waitingAnswers' => localDigits(l.hubToDecide(n)),
      'waitingChats' => localDigits(l.hubWaiting(n)),
      _ => localDigits(l.hubOpen(n)),
    };
  }
}
