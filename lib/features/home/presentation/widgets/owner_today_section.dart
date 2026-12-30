import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/home_summary.dart';
import '../cubit/owner_home_cubit.dart';
import 'owner_section.dart';

/// Block "Today": 2–4 equal tiles chosen by business type, from today's money
/// (GET /reports/home for a one-day range) and the /workspace/today counters.
/// A counter tile only appears when the backend actually returned that counter,
/// so no tile ever shows an invented zero.
class OwnerTodaySection extends StatelessWidget {
  const OwnerTodaySection({super.key});

  /// Counter keys to try per business type (besides the always-on "Sales
  /// today"). Only those present in /workspace/today are rendered.
  static List<String> _countersFor(String? type) => switch (type) {
        'retail' || 'pharmacy' || 'restaurant' => <String>['ordersToFulfil', 'lowStock', 'myOverdueTasks'],
        'ecommerce' => <String>['ordersToFulfil', 'activeDeliveries', 'lowStock'],
        'furniture' => <String>['ordersToFulfil', 'activeDeliveries', 'myOverdueTasks'],
        'agency' || 'services' || 'freelancer' => <String>['followUpsDue', 'openDeals', 'myOverdueTasks'],
        _ => <String>['myOverdueTasks', 'openDeals', 'pendingLeave'],
      };

  static (String, IconData, Color) _counterStyle(AppLocalizations l, String key) => switch (key) {
        'waitingChats' => (l.homeChatsWaiting, Icons.forum_outlined, AppColors.warning),
        'ordersToFulfil' => (l.ownerTileOrders, Icons.receipt_long_outlined, AppColors.brandBlue),
        'activeDeliveries' => (l.ownerTileActiveDeliveries, Icons.local_shipping_outlined, AppColors.brandTeal),
        'lowStock' => (l.ownerCardLowStock, Icons.inventory_2_outlined, AppColors.warning),
        'myOverdueTasks' => (l.ownerTileOverdueTasks, Icons.assignment_late_outlined, AppColors.warning),
        'openDeals' => (l.ownerTileOpenDeals, Icons.handshake_outlined, AppColors.brandBlue),
        'followUpsDue' => (l.ownerTileFollowUps, Icons.event_repeat_outlined, AppColors.brandTeal),
        'pendingLeave' => (l.ownerTilePendingLeave, Icons.beach_access_outlined, AppColors.brandTeal),
        _ => (l.ownerTileOpenTasks, Icons.task_alt_outlined, AppColors.brandBlue),
      };

  /// Where a tile leads; null while its page is not in the app.
  static String? _pathFor(String key) => switch (key) {
        'waitingChats' => '/messages',
        'ordersToFulfil' => '/orders',
        'activeDeliveries' => '/deliveries',
        'lowStock' => '/stock',
        'myOverdueTasks' => '/tasks',
        'pendingLeave' => '/team',
        'followUpsDue' => '/follow-ups',
        'openDeals' => '/deals',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
      builder: (BuildContext context, OsState<WorkspaceSnapshot> ws) {
        if (ws is! OsLoaded<WorkspaceSnapshot>) return const SizedBox.shrink();
        final WorkspaceAccess access = ws.data.access;
        final TodayCounters counters = ws.data.today;

        final List<_Tile> tiles = <_Tile>[];
        // A customer who waits comes first, in every kind of business.
        for (final String key in <String>[
          if ((counters['waitingChats'] ?? 0) > 0) 'waitingChats',
          ..._countersFor(access.businessType),
        ]) {
          final int? n = counters[key];
          if (n == null) continue;
          final (String label, IconData icon, Color color) = _counterStyle(l, key);
          tiles.add(_Tile(label: label, value: localDigits('$n'), icon: icon, color: color, path: _pathFor(key)));
          if (tiles.length >= 3) break; // Sales today + 3 = 4 tiles max.
        }

        return OwnerSection(
          title: l.ownerTodayTitle,
          child: _TileGrid(tiles: tiles),
        );
      },
    );
  }
}

/// A single today tile's data. The "Sales today" tile is resolved separately so
/// it can read the OwnerHomeCubit money and show an optional "vs last week".
class _Tile {
  const _Tile({required this.label, required this.value, required this.icon, required this.color, this.path});
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? path;
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});
  final List<_Tile> tiles;

  /// What was done on the page changes the number on its tile.
  static Future<void> _open(BuildContext context, String path) async {
    final WorkspaceCubit workspace = context.read<WorkspaceCubit>();
    await context.push(path);
    await workspace.load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // "Sales today" always leads, built from today's money.
    return BlocBuilder<OwnerHomeCubit, OwnerHomeState>(
      buildWhen: (OwnerHomeState a, OwnerHomeState b) => a.today != b.today,
      builder: (BuildContext context, OwnerHomeState state) {
        final List<Widget> cells = <Widget>[
          _SalesTodayTile(section: state.today),
          for (final _Tile t in tiles)
            RqStatCard(
                label: t.label,
                value: t.value,
                icon: t.icon,
                iconColor: t.color,
                onTap: t.path == null ? null : () => _open(context, t.path!)),
        ];
        // Two equal columns; IntrinsicHeight keeps the row's tiles equal height.
        final List<Widget> rows = <Widget>[];
        for (int i = 0; i < cells.length; i += 2) {
          final List<Widget> row = <Widget>[Expanded(child: cells[i])];
          row.add(const SizedBox(width: AppSpacing.md));
          row.add(i + 1 < cells.length ? Expanded(child: cells[i + 1]) : const Expanded(child: SizedBox.shrink()));
          rows.add(Padding(
            padding: EdgeInsets.only(bottom: i + 2 < cells.length ? AppSpacing.md : 0),
            child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: row)),
          ));
        }
        return Semantics(label: l.ownerTodayTitle, child: Column(children: rows));
      },
    );
  }
}

class _SalesTodayTile extends StatelessWidget {
  const _SalesTodayTile({required this.section});
  final HomeSection<HomeSummary> section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return switch (section) {
      SectionData<HomeSummary>(:final HomeSummary data) => RqStatCard(
          label: l.ownerTileSalesToday,
          value: formatMoney(data.collected, currencyCode: data.currencyCode),
          icon: Icons.point_of_sale_outlined,
          iconColor: AppColors.positive,
          onTap: () => context.push('/invoices'),
          // Compare with last week only when today is ahead. Keep the pill short
          // (just the change) so it fits a half-width tile; the up arrow carries
          // the "ahead" meaning.
          trend: (data.collectedChangePct ?? 0) > 0
              ? RqTrend(label: formatChangePct(data.collectedChangePct!), direction: RqTrendDirection.up)
              : null,
        ),
      SectionLoading<HomeSummary>() => const RqCard(child: SizedBox(height: 72, child: RqSkeleton())),
      _ => RqStatCard(label: l.ownerTileSalesToday, value: '—', icon: Icons.point_of_sale_outlined),
    };
  }
}
