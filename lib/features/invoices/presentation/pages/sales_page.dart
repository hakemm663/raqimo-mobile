import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/live/live_refresh.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../../products/presentation/pages/products_page.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/invoice_groups.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';
import '../pages/invoice_detail_page.dart';
import '../widgets/invoice_tile.dart';

/// A single entry in the Sales tab bar.
class SalesTab {
  const SalesTab({
    required this.label,
    required this.icon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

/// The Sales hub: Invoices | Customers | Products.
///
/// Tabs are derived from [WorkspaceCubit] in context so they always reflect
/// the person's modules. [extraTabs] lets the coordinator inject future tabs
/// (e.g. Orders) between Invoices and Customers without editing this file.
class SalesPage extends StatelessWidget {
  const SalesPage({this.extraTabs = const <SalesTab>[], super.key});

  final List<SalesTab> extraTabs;

  @override
  Widget build(BuildContext context) {
    final OsState<WorkspaceSnapshot> wsState =
        context.watch<WorkspaceCubit>().state;
    if (wsState is! OsLoaded<WorkspaceSnapshot>) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final WorkspaceAccess access = wsState.data.access;
    final AppLocalizations l = AppLocalizations.of(context)!;

    final List<SalesTab> tabs = <SalesTab>[
      if (access.showsTab('invoices'))
        SalesTab(
          label: l.navInvoices,
          icon: Icons.receipt_long_outlined,
          builder: (_) => _InvoicesTabBody(access: access),
        ),
      ...extraTabs,
      if (access.showsTab('customers'))
        SalesTab(
          label: l.navCustomers,
          icon: Icons.people_outline_rounded,
          builder: (_) => CustomersListPage.tabBody(),
        ),
      if (access.showsTab('products'))
        SalesTab(
          label: l.navProducts,
          icon: Icons.inventory_2_outlined,
          builder: (_) => ProductsPage.tabBody(),
        ),
    ];

    if (tabs.isEmpty) return const Scaffold(body: SizedBox.shrink());

    return DefaultTabController(
      length: tabs.length,
      child: _SalesScaffold(tabs: tabs),
    );
  }
}

// ─────────────────────────── scaffold ────────────────────────────────────────

class _SalesScaffold extends StatelessWidget {
  const _SalesScaffold({required this.tabs});
  final List<SalesTab> tabs;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: RqBrandBar(
        title: AppLocalizations.of(context)!.navSales,
        bottom: TabBar(
          indicatorSize: TabBarIndicatorSize.label,
          indicatorColor: AppColors.brand,
          dividerColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          labelColor: AppColors.brand,
          unselectedLabelColor: isDark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
          tabs: <Widget>[for (final SalesTab t in tabs) Tab(text: t.label)],
        ),
      ),
      body: TabBarView(
        children: <Widget>[
          for (final SalesTab t in tabs) Builder(builder: t.builder),
        ],
      ),
    );
  }
}

// ─────────────────────────── invoices tab ────────────────────────────────────

class _InvoicesTabBody extends StatelessWidget {
  const _InvoicesTabBody({required this.access});
  final WorkspaceAccess access;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InvoicesCubit>(
      create: (_) => getIt<InvoicesCubit>()..load(),
      child: Builder(
        builder: (BuildContext context) => LiveRefresh(
          routes: const <String>{'invoices'},
          onNews: () => context.read<InvoicesCubit>().refresh(),
          child: _InvoicesTabView(access: access),
        ),
      ),
    );
  }
}

class _InvoicesTabView extends StatelessWidget {
  const _InvoicesTabView({required this.access});
  final WorkspaceAccess access;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoicesCubit, InvoicesState>(
      builder: (BuildContext ctx, InvoicesState state) => switch (state) {
        InvoicesLoading() =>
          const RqSkeletonPage(),
        InvoicesOffline() => RqErrorState.offline(
            title: AppLocalizations.of(ctx)!.offlineStateTitle,
            message: AppLocalizations.of(ctx)!.offlineStateBody,
            retryLabel: AppLocalizations.of(ctx)!.retry,
            onRetry: () => ctx.read<InvoicesCubit>().load(),
          ),
        InvoicesError(:final String message) => RqErrorState(
            title: AppLocalizations.of(ctx)!.loadInvoicesError,
            message: message,
            retryLabel: AppLocalizations.of(ctx)!.retry,
            onRetry: () => ctx.read<InvoicesCubit>().load(),
          ),
        InvoicesEmpty() => RqEmptyState(
            icon: Icons.receipt_long_outlined,
            title: AppLocalizations.of(ctx)!.noInvoicesYet,
            actionLabel: access.showsCreate('invoices')
                ? AppLocalizations.of(ctx)!.createFirstInvoice
                : null,
            onAction: access.showsCreate('invoices')
                ? () => ctx.push('/invoices/new')
                : null,
          ),
        InvoicesLoaded(:final List<InvoiceListItem> invoices) =>
          _InvoicesLoadedBody(invoices: invoices, access: access),
      },
    );
  }
}

class _InvoicesLoadedBody extends StatelessWidget {
  const _InvoicesLoadedBody({
    required this.invoices,
    required this.access,
  });
  final List<InvoiceListItem> invoices;
  final WorkspaceAccess access;

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String biz = getIt<BusinessContextCubit>().currencyCode;

    // All grouping/sorting in the domain — never in build().
    final InvoiceGroups groups = groupInvoices(invoices, today, biz);

    return RqRefresh(
      onRefresh: () => context.read<InvoicesCubit>().load(),
      child: ListView(
        padding:
            EdgeInsets.fromLTRB(16, 12, 16, pageBottomPadding(context)),
        children: <Widget>[
          // ── Summary card ──────────────────────────────────────────────
          _OwedLateCard(
            totalOwed: groups.totalOwed,
            totalLate: groups.totalLate,
            currency: groups.businessCurrency,
          ),
          const SizedBox(height: 20),

          // ── Needs action ──────────────────────────────────────────────
          if (groups.needsAction.isNotEmpty) ...<Widget>[
            _SectionHeader(l.salesNeedsAction),
            const SizedBox(height: 8),
            _InvoiceSection(
              invoices: groups.needsAction,
              today: today,
              onReturn: () => context.read<InvoicesCubit>().load(),
            ),
            const SizedBox(height: 20),
          ],

          // ── Waiting for payment ───────────────────────────────────────
          if (groups.waitingForPayment.isNotEmpty) ...<Widget>[
            _SectionHeader(l.salesWaitingForPayment),
            const SizedBox(height: 8),
            _InvoiceSection(
              invoices: groups.waitingForPayment,
              today: today,
              onReturn: () => context.read<InvoicesCubit>().load(),
            ),
            const SizedBox(height: 20),
          ],

          // ── Paid ──────────────────────────────────────────────────────
          if (groups.paid.isNotEmpty) ...<Widget>[
            _SectionHeader(l.filterPaid),
            const SizedBox(height: 8),
            _InvoiceSection(
              invoices: groups.paid,
              today: today,
              onReturn: () => context.read<InvoicesCubit>().load(),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────── section card ────────────────────────────────────

/// One card wrapping all rows of a section. Rows use equal (symmetric) insets.
class _InvoiceSection extends StatefulWidget {
  const _InvoiceSection({
    required this.invoices,
    required this.today,
    required this.onReturn,
  });
  final List<InvoiceListItem> invoices;
  final DateTime today;
  final VoidCallback onReturn;

  @override
  State<_InvoiceSection> createState() => _InvoiceSectionState();
}

class _InvoiceSectionState extends State<_InvoiceSection> {
  static const int _page = 30;
  int _shown = _page;

  @override
  Widget build(BuildContext context) {
    final List<InvoiceListItem> invoices = widget.invoices;
    final int count = math.min(_shown, invoices.length);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color:
            isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < count; i++) ...<Widget>[
            if (i > 0) const RqRowDivider(startInset: 56),
            InvoiceTile(
              invoice: invoices[i],
              onTap: () async {
                await Navigator.of(context, rootNavigator: true).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        InvoiceDetailPage(invoiceId: invoices[i].id),
                  ),
                );
                widget.onReturn();
              },
            ),
          ],
          if (count < invoices.length)
            TextButton(
              onPressed: () => setState(() => _shown += _page),
              child: Text(AppLocalizations.of(context)!.ownerShowMore),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────── owed/late summary card ──────────────────────────

class _OwedLateCard extends StatelessWidget {
  const _OwedLateCard({
    required this.totalOwed,
    required this.totalLate,
    required this.currency,
  });
  final double totalOwed;
  final double totalLate;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double lateFraction =
        totalOwed > 0 ? (totalLate / totalOwed).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l.salesOwedToYou,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    formatMoney(totalOwed, currencyCode: currency),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            if (totalLate > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(l.salesLateLabel,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    formatMoney(totalLate, currencyCode: currency),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.warning,
                        ),
                  ),
                ],
              ),
          ]),
          const SizedBox(height: 12),
          // Aging bar: amber = late, teal = not yet due
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Row(children: <Widget>[
                if (lateFraction > 0)
                  Flexible(
                    flex: (lateFraction * 100).round(),
                    child: const ColoredBox(
                        color: AppColors.warning, child: SizedBox.expand()),
                  ),
                if (lateFraction < 1)
                  Flexible(
                    flex: ((1 - lateFraction) * 100).round().clamp(1, 100),
                    child: ColoredBox(
                        color: AppColors.info.withValues(alpha: 0.6),
                        child: const SizedBox.expand()),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── section header ──────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
