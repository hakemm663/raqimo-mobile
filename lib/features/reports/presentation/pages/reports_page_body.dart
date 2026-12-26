part of 'reports_page.dart';

T? _dataOf<T>(CardData<T> card) => switch (card) {
      CardOk<T>(:final T data) => data,
      CardErr<T>() => null,
    };

/// The cards of one part. Each shows its own failure, so one that did not load
/// never blanks the page.
class _Part extends StatelessWidget {
  const _Part({required this.data, required this.children, super.key});
  final ReportsLoaded data;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RqRefresh(
        onRefresh: () => Future.wait(<Future<void>>[
          context.read<ReportsCubit>().load(data.period),
          context.read<ReportExtrasCubit>().load(quiet: true),
        ]),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, pageBottomPadding(context) + AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );
}

class _ChartsPart extends StatelessWidget {
  const _ChartsPart(this.data);
  final ReportsLoaded data;

  @override
  Widget build(BuildContext context) {
    final String cur = data.currencyCode;
    void retry() => context.read<ReportsCubit>().load(data.period);
    void retrySales() => context.read<ReportExtrasCubit>().load(quiet: true);
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return _Part(key: const PageStorageKey<String>('charts'), data: data, children: <Widget>[
      ReportMoneyCard(result: data.moneyResult, period: data.period, currencyCode: cur, onRetry: retry),
      gap,
      BlocBuilder<ReportExtrasCubit, LoadState<ReportExtras>>(
        builder: (_, LoadState<ReportExtras> s) => switch (s) {
          LoadDone<ReportExtras>(:final ReportExtras data) => switch (data.sales) {
              final CardData<SalesOverview> sales => Column(children: <Widget>[
                  PipelineCard(result: sales, currencyCode: cur, onRetry: retrySales),
                  gap,
                  BuyersCard(result: sales, currencyCode: cur, onRetry: retrySales),
                  gap,
                ]),
              // A business without deals has no sales charts.
              null => const SizedBox.shrink(),
            },
          _ => const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: RqSkeleton(height: 260, width: double.infinity, radius: AppRadius.card),
            ),
        },
      ),
      MonthByMonthCard(result: data.monthsResult, currencyCode: cur, onRetry: retry),
      gap,
      ReportCostsCard(expensesResult: data.expensesResult, currencyCode: cur, onRetry: retry),
    ]);
  }
}

class _NotesPart extends StatelessWidget {
  const _NotesPart(this.data);
  final ReportsLoaded data;

  void _openCustomer(BuildContext context, String customerId) => Navigator.of(context, rootNavigator: true)
      .push<void>(MaterialPageRoute<void>(builder: (_) => CustomerDetailPage(customerId: customerId)));

  void _openDecision(BuildContext context, Decision decision) {
    final String? route = decisionRoute(decision);
    if (route != null) context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String cur = data.currencyCode;
    void retry() => context.read<ReportsCubit>().load(data.period);
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return _Part(key: const PageStorageKey<String>('notes'), data: data, children: <Widget>[
      BlocBuilder<ReportExtrasCubit, LoadState<ReportExtras>>(
        builder: (_, LoadState<ReportExtras> s) => s is LoadDone<ReportExtras> && s.data.access != null
            ? ReportQuickActions(s.data.access!)
            : const SizedBox.shrink(),
      ),
      BusinessReviewCard(
        review: reviewBusiness(now: data.summary, before: data.previousSummary, costs: _dataOf(data.expensesResult)),
        periodLabel: switch (data.period) {
          ReportsPeriod.month => l.ownerPeriodMonth,
          ReportsPeriod.d30 => l.ownerPeriod30d,
          ReportsPeriod.quarter => l.ownerPeriodQuarter,
          ReportsPeriod.year => l.ownerPeriodYtd,
        },
        currencyCode: cur,
      ),
      gap,
      ReportDecisionsCard(
        report: _dataOf(data.decisionsResult),
        currencyCode: cur,
        onOpenDecision: (Decision d) => _openDecision(context, d),
        onRetry: retry,
      ),
      gap,
      ReportOwedCard(
        debtorsResult: data.topDebtorsResult,
        currencyCode: cur,
        onOpenCustomer: (String id) => _openCustomer(context, id),
        onRetry: retry,
      ),
      gap,
      ReportCustomersCard(
        customersResult: data.topCustomersResult,
        currencyCode: cur,
        onOpenCustomer: (String id) => _openCustomer(context, id),
        onRetry: retry,
      ),
      gap,
      ReportProductsCard(
        decisionsResult: data.decisionsResult,
        currencyCode: cur,
        period: data.period,
        onOpenProduct: (String id) => context.push('/products/$id'),
        onRetry: retry,
      ),
      const SizedBox(height: AppSpacing.sm),
      const ReportWebRow(),
    ]);
  }
}
