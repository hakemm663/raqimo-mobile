import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/animated_count_text.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/entities/invoice_status.dart';
import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';
import '../widgets/invoice_tile.dart';
import 'create_invoice_page.dart';

class InvoicesListPage extends StatelessWidget {
  const InvoicesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InvoicesCubit>(
      create: (_) => getIt<InvoicesCubit>()..load(),
      child: const _InvoicesListView(),
    );
  }

  @visibleForTesting
  static Widget buildForTest({required InvoicesCubit cubit}) =>
      BlocProvider<InvoicesCubit>.value(
          value: cubit, child: const _InvoicesListView());
}

/// Client-side status filters (snappy; the full list is already loaded).
enum _Filter {
  all(null),
  overdue(InvoiceStatus.overdue),
  sent(InvoiceStatus.sent),
  partial(InvoiceStatus.partial),
  paid(InvoiceStatus.paid),
  draft(InvoiceStatus.draft),
  voided(InvoiceStatus.voided);

  const _Filter(this.status);
  final InvoiceStatus? status;

  bool matches(InvoiceListItem i) => switch (this) {
        _Filter.all => true,
        _Filter.overdue => i.isLateOn(DateTime.now()),
        _ => i.status == status,
      };

  String label(AppLocalizations l) => switch (this) {
        _Filter.all => l.filterAll,
        _Filter.overdue => l.filterOverdue,
        _Filter.sent => l.filterSent,
        _Filter.partial => l.filterPartlyPaid,
        _Filter.paid => l.filterPaid,
        _Filter.draft => l.filterDraft,
        _Filter.voided => l.filterVoided,
      };
}

class _InvoicesListView extends StatefulWidget {
  const _InvoicesListView();

  @override
  State<_InvoicesListView> createState() => _InvoicesListViewState();
}

class _InvoicesListViewState extends State<_InvoicesListView> {
  _Filter _filter = _Filter.all;

  /// Search field controller — created in State, never in build().
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearch);
  }

  void _onSearch() {
    final String q = _searchCtrl.text.trim().toLowerCase();
    if (q != _searchQuery) setState(() => _searchQuery = q);
  }

  @override
  void dispose() {
    _searchCtrl
      ..removeListener(_onSearch)
      ..dispose();
    super.dispose();
  }

  Future<void> _createInvoice(BuildContext context) async {
    final bool? created = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const CreateInvoicePage()),
    );
    if (created == true && context.mounted) {
      await context.read<InvoicesCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RqAppBar(
        title: AppLocalizations.of(context)!.invoicesTitle,
        actions: <Widget>[
          RqIconChip(
            tooltip: AppLocalizations.of(context)!.createNewInvoice,
            child: const Icon(Icons.add_rounded),
            onTap: () => _createInvoice(context),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            // Search bar — sits between header and list so it doesn't scroll.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.searchInvoices,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          tooltip: AppLocalizations.of(context)!.clearSearch,
                          onPressed: () => _searchCtrl.clear(),
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<InvoicesCubit, InvoicesState>(
                builder: (BuildContext context, InvoicesState state) {
                  return switch (state) {
                    InvoicesLoading() => const SkeletonList(),
                    InvoicesError(:final String message) => RqErrorState(
                        title: AppLocalizations.of(context)!.loadInvoicesError,
                        message: message,
                        retryLabel: AppLocalizations.of(context)!.retry,
                        onRetry: () => context.read<InvoicesCubit>().load(),
                      ),
                    InvoicesOffline() => RqErrorState.offline(
                        title: AppLocalizations.of(context)!.offlineStateTitle,
                        message: AppLocalizations.of(context)!.offlineStateBody,
                        retryLabel: AppLocalizations.of(context)!.retry,
                        onRetry: () => context.read<InvoicesCubit>().load(),
                      ),
                    InvoicesEmpty() => RqEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: AppLocalizations.of(context)!.noInvoicesYet,
                        actionLabel: AppLocalizations.of(context)!.createFirstInvoice,
                        onAction: () => _createInvoice(context),
                      ),
                    InvoicesLoaded(:final List<InvoiceListItem> invoices) =>
                      _LoadedList(
                        invoices: invoices,
                        filter: _filter,
                        onFilter: (f) => setState(() => _filter = f),
                        searchQuery: _searchQuery,
                      ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadedList extends StatelessWidget {
  const _LoadedList({
    required this.invoices,
    required this.filter,
    required this.onFilter,
    required this.searchQuery,
  });

  final List<InvoiceListItem> invoices;
  final _Filter filter;
  final ValueChanged<_Filter> onFilter;
  final String searchQuery;

  /// Non-voided invoices — used for the banner count and outstanding total
  /// so voided invoices do not inflate these figures.
  List<InvoiceListItem> _activeInvoices() => invoices
      .where((InvoiceListItem i) => i.status != InvoiceStatus.voided)
      .toList();

  @override
  Widget build(BuildContext context) {
    final List<InvoiceListItem> active = _activeInvoices();

    // The total and its count describe the same invoices: every open one,
    // partly paid included, whatever the filter or search shows.
    // Only issued invoices (sent/partial/overdue) count — not drafts.
    final List<InvoiceListItem> open =
        invoices.where((InvoiceListItem i) => i.isOpen).toList();
    final double outstanding =
        open.fold<double>(0, (double s, InvoiceListItem i) => s + i.outstanding);
    final String currency =
        invoices.isNotEmpty ? invoices.first.currencyCode : 'EGP';

    // Filter by status first, then apply search query.
    final List<InvoiceListItem> byStatus = filter.status == null
        ? invoices
        : invoices.where(filter.matches).toList();

    final List<InvoiceListItem> filtered = searchQuery.isEmpty
        ? byStatus
        : byStatus.where((InvoiceListItem i) {
            final String q = searchQuery;
            return i.invoiceNumber.toLowerCase().contains(q) ||
                (i.customerName?.toLowerCase().contains(q) ?? false);
          }).toList();

    return RqRefresh(
      onRefresh: () => context.read<InvoicesCubit>().load(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: _OutstandingBanner(
                  outstanding: outstanding,
                  currency: currency,
                  openCount: open.length),
            ),
          ),
          SliverToBoxAdapter(
            // Pass the full list so the 'Void' chip still shows its count.
            child: _FilterBar(
                invoices: invoices,
                active: active,
                selected: filter,
                onSelect: onFilter),
          ),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Builder(
                    builder: (BuildContext context) {
                      final AppLocalizations l = AppLocalizations.of(context)!;
                      return Text(
                        searchQuery.isNotEmpty
                            ? l.noResultsForQuery(searchQuery)
                            : l.noFilteredInvoices(filter.label(l).toLowerCase()),
                        style: Theme.of(context).textTheme.bodyMedium,
                      );
                    },
                  ),
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (BuildContext context, int i) => InvoiceTile(
                invoice: filtered[i],
                onReturn: () => context.read<InvoicesCubit>().load(),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.only(
                bottom: pageBottomPadding(context)),
          ),
        ],
      ),
    );
  }
}

class _OutstandingBanner extends StatelessWidget {
  const _OutstandingBanner({
    required this.outstanding,
    required this.currency,
    required this.openCount,
  });
  final double outstanding;
  final String currency;
  final int openCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            AppColors.brandBlue.withValues(alpha: 0.18),
            AppColors.brand.withValues(alpha: 0.14),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AppLocalizations.of(context)!.totalOutstanding,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              AnimatedCountText.money(
                outstanding,
                currencyCode: currency,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text('$openCount',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              Text(AppLocalizations.of(context)!.openInvoiceCount(openCount),
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.invoices,
    required this.active,
    required this.selected,
    required this.onSelect,
  });

  /// Full list (including void) — needed for the Void filter chip count.
  final List<InvoiceListItem> invoices;

  /// Non-voided invoices — used for the "All" count so void doesn't inflate it.
  final List<InvoiceListItem> active;
  final _Filter selected;
  final ValueChanged<_Filter> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: <Widget>[
          for (final _Filter f in _Filter.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(
                  '${f.label(AppLocalizations.of(context)!)} '
                  '${f == _Filter.all
                      // "All" count = active (non-voided) invoices only.
                      ? active.length
                      // Voided and other status chips count from full list.
                      : invoices.where(f.matches).length}',
                ),
                selected: selected == f,
                onSelected: (_) => onSelect(f),
              ),
            ),
        ],
      ),
    );
  }
}

