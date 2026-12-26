import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/home_cards.dart';
import 'owner_section.dart';

/// "Quick view" cards, chosen by business type and the modules the business
/// has switched on (homeCardsFor). A card is shown only when its destination
/// route already exists; the rest appear automatically as those screens ship.
class OwnerCardsSection extends StatelessWidget {
  const OwnerCardsSection({super.key});

  /// Destination for each card — null means the screen isn't built yet, so the
  /// card is hidden until it is. Only routes registered in the router today.
  static const Map<HomeCard, String> _routes = <HomeCard, String>{
    HomeCard.invoices: '/invoices',
    HomeCard.depositsDue: '/invoices',
    HomeCard.deals: '/deals',
    HomeCard.dealsToFollowUp: '/follow-ups',
    HomeCard.proposalsWaiting: '/proposals',
  };

  static (String, IconData) _style(AppLocalizations l, HomeCard c) => switch (c) {
        HomeCard.todaysSales => (l.ownerCardTodaysSales, Icons.point_of_sale_outlined),
        HomeCard.openShift => (l.ownerCardOpenShift, Icons.store_mall_directory_outlined),
        HomeCard.lowStock => (l.ownerCardLowStock, Icons.inventory_2_outlined),
        HomeCard.ordersToPrepare => (l.ownerCardOrdersToPrepare, Icons.receipt_long_outlined),
        HomeCard.newOrders => (l.ownerCardNewOrders, Icons.shopping_bag_outlined),
        HomeCard.deliveriesOnRoad => (l.ownerCardDeliveriesOnRoad, Icons.local_shipping_outlined),
        HomeCard.ordersInProgress => (l.ownerCardOrdersInProgress, Icons.pending_actions_outlined),
        HomeCard.depositsDue => (l.ownerCardDepositsDue, Icons.payments_outlined),
        HomeCard.deliveries => (l.ownerCardDeliveries, Icons.local_shipping_outlined),
        HomeCard.dealsToFollowUp => (l.ownerCardDealsToFollowUp, Icons.handshake_outlined),
        HomeCard.projectsAtRisk => (l.ownerCardProjectsAtRisk, Icons.warning_amber_outlined),
        HomeCard.proposalsWaiting => (l.ownerCardProposalsWaiting, Icons.description_outlined),
        HomeCard.deals => (l.ownerCardDeals, Icons.handshake_outlined),
        HomeCard.invoices => (l.navInvoices, Icons.request_quote_outlined),
        HomeCard.tasks => (l.ownerCardTasks, Icons.task_alt_outlined),
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
      builder: (BuildContext context, OsState<WorkspaceSnapshot> state) {
        if (state is! OsLoaded<WorkspaceSnapshot>) return const SizedBox.shrink();
        final WorkspaceAccess access = state.data.access;
        final List<HomeCard> cards = homeCardsFor(access.businessType, modules: access.modules)
            .where((HomeCard c) => _routes.containsKey(c))
            .toList(growable: false);
        if (cards.isEmpty) return const SizedBox.shrink();

        final AppLocalizations l = AppLocalizations.of(context)!;
        return OwnerSection(
          title: l.ownerQuickViewTitle,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final bool single = c.maxWidth < 260;
              final int perRow = single ? 1 : 2;
              final List<Widget> rows = <Widget>[];
              for (int i = 0; i < cards.length; i += perRow) {
                final List<Widget> cells = <Widget>[];
                for (int j = i; j < i + perRow && j < cards.length; j++) {
                  if (j > i) cells.add(const SizedBox(width: AppSpacing.md));
                  cells.add(Expanded(child: _CardTile(card: cards[j], path: _routes[cards[j]]!)));
                }
                if (perRow == 2 && cells.length == 1) {
                  cells.add(const SizedBox(width: AppSpacing.md));
                  cells.add(const Expanded(child: SizedBox.shrink()));
                }
                rows.add(Padding(
                  padding: EdgeInsets.only(bottom: i + perRow < cards.length ? AppSpacing.md : 0),
                  // IntrinsicHeight bounds the row so stretch gives equal card
                  // heights (a bare stretch under a scroll view is unbounded).
                  child: IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells),
                  ),
                ));
              }
              return Column(children: rows);
            },
          ),
        );
      },
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.path});
  final HomeCard card;
  final String path;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final (String label, IconData icon) = OwnerCardsSection._style(l, card);
    return RqCard(
      onTap: () => context.push(path),
      semanticLabel: label,
      child: Row(
        children: <Widget>[
          RqIconTile(icon: icon, color: AppColors.brandBlue, size: 36),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: Theme.of(context).hintColor),
        ],
      ),
    );
  }
}
