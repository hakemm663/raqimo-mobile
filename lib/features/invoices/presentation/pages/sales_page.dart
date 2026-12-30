import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/live/live_refresh.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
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
import '../../domain/find_invoices.dart';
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
    final OsState<WorkspaceSnapshot> wsState = context.watch<WorkspaceCubit>().state;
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
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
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

/// The invoices as a page of their own, for people without the Sales tab.
class InvoicesPage extends StatelessWidget {
  const InvoicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final OsState<WorkspaceSnapshot> ws = context.watch<WorkspaceCubit>().state;
    if (ws is! OsLoaded<WorkspaceSnapshot>) {
      return Scaffold(
        appBar: RqAppBar(title: l.invoicesTitle),
        body: ws is OsFailed<WorkspaceSnapshot>
            ? RqErrorState(
                title: l.loadInvoicesError,
                message: failureText(l, ws.failure),
                retryLabel: l.retry,
                onRetry: context.read<WorkspaceCubit>().load,
              )
            : const RqSkeletonPage(),
      );
    }
    final WorkspaceAccess access = ws.data.access;
    return Scaffold(
      appBar: RqAppBar(title: l.invoicesTitle, actions: <Widget>[
        if (access.showsCreate('invoices'))
          RqIconChip(
            tooltip: l.newInvoice,
            onTap: () => context.push('/invoices/new'),
            child: const Icon(Icons.add_rounded),
          ),
      ]),
      body: _InvoicesTabBody(access: access),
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
        InvoicesLoading() => const RqSkeletonPage(),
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
            actionLabel: access.showsCreate('invoices') ? AppLocalizations.of(ctx)!.createFirstInvoice : null,
            onAction: access.showsCreate('invoices') ? () => ctx.push('/invoices/new') : null,
          ),
        InvoicesLoaded(:final List<InvoiceListItem> invoices) => _InvoicesLoadedBody(invoices: invoices),
      },
    );
  }
}

class _InvoicesLoadedBody extends StatefulWidget {
  const _InvoicesLoadedBody({required this.invoices});
  final List<InvoiceListItem> invoices;

  @override
  State<_InvoicesLoadedBody> createState() => _InvoicesLoadedBodyState();
}

class _InvoicesLoadedBodyState extends State<_InvoicesLoadedBody> {
  final TextEditingController _search = TextEditingController();
  InvoiceFilter _filter = InvoiceFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reload() => context.read<InvoicesCubit>().load();

  static String _label(AppLocalizations l, InvoiceFilter f) => switch (f) {
        InvoiceFilter.all => l.filterAll,
        InvoiceFilter.open => l.filterOpen,
        InvoiceFilter.late => l.filterOverdue,
        InvoiceFilter.paid => l.filterPaid,
        InvoiceFilter.draft => l.filterDraft,
      };

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool narrowed = _filter != InvoiceFilter.all || _search.text.trim().isNotEmpty;
    return RqRefresh(
      onRefresh: () => context.read<InvoicesCubit>().load(),
      child: ListView(
        padding: AppSpacing.page.copyWith(top: AppSpacing.md, bottom: pageBottomPadding(context)),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          RqSearchField(
            controller: _search,
            hint: l.invSearch,
            onChanged: (_) => setState(() {}),
            onClear: () => setState(_search.clear),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(children: <Widget>[
              for (final InvoiceFilter f in InvoiceFilter.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: RqChip(
                    label: _label(l, f),
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (narrowed) ..._found(l, today) else ..._groups(l, today),
        ],
      ),
    );
  }

  List<Widget> _found(AppLocalizations l, DateTime today) {
    final List<InvoiceListItem> found = findInvoices(widget.invoices, today, filter: _filter, query: _search.text);
    return <Widget>[
      if (found.isEmpty)
        RqEmptyState(icon: Icons.search_off_rounded, title: l.invNoneFound)
      else
        // A new key: the list starts from its first page again.
        _InvoiceSection(
          key: ValueKey<String>('${_filter.name} ${_search.text}'),
          invoices: found,
          today: today,
          onReturn: _reload,
        ),
    ];
  }

  List<Widget> _groups(AppLocalizations l, DateTime today) {
    // All grouping/sorting in the domain — never in build().
    final InvoiceGroups groups = groupInvoices(widget.invoices, today, getIt<BusinessContextCubit>().currencyCode);
    return <Widget>[
      _OwedLateCard(
        totalOwed: groups.totalOwed,
        totalLate: groups.totalLate,
        currency: groups.businessCurrency,
      ),
      const SizedBox(height: AppSpacing.md),
      RqCard(
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          RqListRow(
            leading: const RqIconTile(icon: Icons.event_repeat_outlined, color: AppColors.brandBlue),
            title: l.schedTitle,
            subtitle: l.schedHint,
            onTap: () => context.push('/recurring-invoices'),
          ),
          const RqRowDivider(startInset: 68),
          RqListRow(
            leading: const RqIconTile(icon: Icons.notifications_active_outlined, color: AppColors.warning),
            title: l.remTitle,
            subtitle: l.remHint,
            onTap: () => context.push('/payment-reminders'),
          ),
        ]),
      ),
      for (final (String title, List<InvoiceListItem> rows) in <(String, List<InvoiceListItem>)>[
        (l.salesNeedsAction, groups.needsAction),
        (l.salesWaitingForPayment, groups.waitingForPayment),
        (l.filterPaid, groups.paid),
      ])
        if (rows.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          _SectionHeader(title),
          const SizedBox(height: AppSpacing.sm),
          _InvoiceSection(invoices: rows, today: today, onReturn: _reload),
        ],
    ];
  }
}

// ─────────────────────────── section card ────────────────────────────────────

/// One card wrapping all rows of a section. Rows use equal (symmetric) insets.
class _InvoiceSection extends StatefulWidget {
  const _InvoiceSection({
    required this.invoices,
    required this.today,
    required this.onReturn,
    super.key,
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
    return RqCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < count; i++) ...<Widget>[
            if (i > 0) const RqRowDivider(startInset: 56),
            InvoiceTile(
              invoice: invoices[i],
              onTap: () async {
                await Navigator.of(context, rootNavigator: true).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => InvoiceDetailPage(invoiceId: invoices[i].id),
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
    final double lateFraction = totalOwed > 0 ? (totalLate / totalOwed).clamp(0.0, 1.0) : 0.0;

    return RqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l.salesOwedToYou, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    formatMoney(totalOwed, currencyCode: currency),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            if (totalLate > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(l.salesLateLabel, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    formatMoney(totalLate, currencyCode: currency),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.warning.ink(context),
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
                    child: const ColoredBox(color: AppColors.warning, child: SizedBox.expand()),
                  ),
                if (lateFraction < 1)
                  Flexible(
                    flex: ((1 - lateFraction) * 100).round().clamp(1, 100),
                    child: ColoredBox(color: AppColors.info.withValues(alpha: 0.6), child: const SizedBox.expand()),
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
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
