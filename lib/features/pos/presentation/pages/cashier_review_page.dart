import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../domain/entities/cashier_review.dart';
import '../../domain/entities/pos_shift.dart';
import '../cubit/cashier_review_cubit.dart';
import '../widgets/shift_views.dart';
import '../widgets/till_parts.dart';
import 'cashier_page.dart';

/// For the manager: what the cashiers sold, who took the money, and what looks
/// wrong. Selling itself stays on the cashier's own page.
class CashierReviewPage extends StatelessWidget {
  const CashierReviewPage({super.key});
  static const String routeName = '/pos/review';

  @override
  Widget build(BuildContext context) => BlocProvider<CashierReviewCubit>(
        create: (_) => getIt<CashierReviewCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'pos', 'orders', 'ops-orders', 'invoices'},
            onNews: () => ctx.read<CashierReviewCubit>().load(quiet: true),
            child: _View(currency: getIt<BusinessContextCubit>().currencyCode),
          ),
        ),
      );

  @visibleForTesting
  static Widget buildForTest(CashierReviewCubit cubit) =>
      BlocProvider<CashierReviewCubit>.value(value: cubit, child: const _View(currency: 'EGP'));
}

class _View extends StatelessWidget {
  const _View({required this.currency});
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CashierReviewCubit cubit = context.read<CashierReviewCubit>();
    return Scaffold(
      appBar: RqAppBar(title: l.counterTitle, actions: <Widget>[
        RqIconChip(
          tooltip: l.counterOpenTill,
          onTap: () => context.push(CashierPage.routeName),
          child: const Icon(Icons.point_of_sale_outlined),
        ),
      ]),
      body: RqRefresh(
        onRefresh: () => cubit.load(quiet: true),
        child: BlocBuilder<CashierReviewCubit, CashierReviewState>(
          builder: (BuildContext ctx, CashierReviewState s) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              _box(Wrap(spacing: AppSpacing.sm, children: <Widget>[
                for (final ReviewPeriod p in ReviewPeriod.values)
                  RqChip(
                    label: switch (p) {
                      ReviewPeriod.today => l.counterToday,
                      ReviewPeriod.week => l.counterWeek,
                      ReviewPeriod.month => l.counterMonth,
                    },
                    selected: p == cubit.period,
                    onTap: () => cubit.show(p),
                  ),
              ])),
              ...switch (s) {
                CashierReviewLoading() => <Widget>[
                    _box(const RqSkeleton(height: 170, radius: 20)),
                    _box(const RqSkeleton(height: 220, radius: 20)),
                  ],
                CashierReviewFailed(:final Failure failure) => <Widget>[
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: RqErrorState(
                          title: l.counterLoadError,
                          message: failureText(l, failure),
                          retryLabel: l.retry,
                          onRetry: cubit.load),
                    ),
                  ],
                CashierReviewLoaded(:final CashierReview review, :final List<AppNotification> alerts) =>
                  _loaded(context, l, review, alerts, cubit.period),
              },
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _box(Widget child) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
        sliver: SliverToBoxAdapter(child: child),
      );

  String _money(double v) => formatMoney(v, currencyCode: currency);

  List<Widget> _loaded(
      BuildContext context, AppLocalizations l, CashierReview r, List<AppNotification> alerts, ReviewPeriod period) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    Widget title(String t) => _box(Semantics(header: true, child: Text(t, style: AppTextStyles.title)));
    return <Widget>[
      if (r.sales.isNotEmpty)
        _box(RqHeroCard(
          label: l.counterTaken,
          amount: _money(r.taken),
          subValues: <RqHeroSubValue>[
            for (final (:String method, :double amount) in r.byMethod.take(3))
              RqHeroSubValue(label: methodLabel(l, method), value: _money(amount)),
          ],
          child: Text(
            <String>[
              l.counterSales(formatNumber(r.count)),
              if (r.unpaid > 0) l.counterUnpaid(formatNumber(r.unpaid)),
            ].join(' · '),
            style: AppTextStyles.body.copyWith(color: Colors.white),
          ),
        )),
      if (r.shifts.isNotEmpty) ...<Widget>[
        title(l.counterDrawers),
        _box(_Rows(<Widget>[for (final PosShift s in r.shifts) _ShiftRow(s, money: _money)])),
      ],
      if (alerts.isNotEmpty) ...<Widget>[
        title(l.counterAlerts),
        _box(_Rows(<Widget>[
          for (final AppNotification n in alerts.take(5))
            RqListRow(
              leading: const RqIconTile(icon: Icons.flag_outlined, color: AppColors.warning),
              title: arabic ? n.titleAr : n.titleEn,
              subtitle: '${arabic ? n.bodyAr : n.bodyEn} · ${formatDateTime(n.createdAt)}',
              showChevron: false,
            ),
        ])),
      ],
      if (r.returns.isNotEmpty) ...<Widget>[
        title(l.counterReturns),
        _box(_Rows(<Widget>[
          for (final CounterReturn x in r.returns)
            RqListRow(
              leading: const RqIconTile(icon: Icons.undo_rounded, color: AppColors.warning),
              title: '${x.exchange ? l.counterExchange : l.counterRefund} · ${isolateText(x.number)}',
              subtitle: <String>[
                formatDateTime(x.at),
                if (x.by case final String by) l.stockBy(isolateText(by)),
                if (x.reason case final String why when why.isNotEmpty) isolateText(why),
              ].join(' · '),
              trailingText: _money(x.total),
              onTap: () => context.push('/orders/${x.orderId}'),
            ),
        ])),
      ],
      if (r.cashiers.isNotEmpty) ...<Widget>[
        title(l.counterByCashier),
        _box(_Rows(<Widget>[
          for (final CashierTotal c in r.cashiers) _CashierRow(c, best: r.cashiers.first.taken, money: _money)
        ])),
      ],
      if (r.sales.isEmpty && r.shifts.isEmpty && r.returns.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(icon: Icons.point_of_sale_outlined, title: l.counterEmpty, message: l.counterEmptyBody),
        )
      else if (r.sales.isNotEmpty) ...<Widget>[
        title(l.counterLatest),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: SliverList.builder(
            itemCount: r.sales.length,
            itemBuilder: (_, int i) => _SaleRow(r.sales[i],
                by: r.nameOf(r.sales[i].sellerId), money: _money, withDate: period != ReviewPeriod.today),
          ),
        ),
      ],
    ];
  }
}

/// A drawer: open with what it should hold, or closed with how it matched.
class _ShiftRow extends StatelessWidget {
  const _ShiftRow(this.shift, {required this.money});
  final PosShift shift;
  final String Function(double) money;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PosShift s = shift;
    final DateTime? closed = s.closedAt;
    final double difference = s.difference ?? 0;
    final (String result, Color color) = closed == null
        ? (l.counterDrawerOpen, AppColors.brandBlue)
        : (drawerDifference(l, difference, money).$1, difference == 0 ? AppColors.positive : AppColors.warning);
    final TextStyle small = AppTextStyles.caption.copyWith(color: softText(context));
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          RqIconTile(icon: Icons.point_of_sale_outlined, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpacing.sm, children: <Widget>[
                  Text(isolateText(s.cashier ?? l.counterUnknown), style: AppTextStyles.bodyStrong),
                  Text(result, style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context))),
                ]),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final String line in <String>[
                closed == null
                    ? l.posShiftOpenedAtTime(formatDateTime(s.openedAt))
                    : '${formatDateTime(s.openedAt)} – ${formatTime(closed)}',
                l.counterSales(formatNumber(s.salesCount)),
                l.counterExpected(money(s.expectedCash)),
                if (s.countedCash case final double counted) l.counterCounted(money(counted)),
              ])
                Text(line, style: small),
              if (s.notes case final String note when note.isNotEmpty) Text(isolateText(note), style: small),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A cashier, with a bar against whoever took the most.
class _CashierRow extends StatelessWidget {
  const _CashierRow(this.cashier, {required this.best, required this.money});
  final CashierTotal cashier;
  final double best;
  final String Function(double) money;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CashierTotal c = cashier;
    final String name = c.name ?? l.counterUnknown;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(children: <Widget>[
          RqIconTile(initials: name.characters.first.toUpperCase(), color: AppColors.brandTeal),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              SizedBox(
                width: double.infinity,
                // The amount goes under a long name instead of cutting it.
                child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpacing.sm, children: <Widget>[
                  Text(isolateText(name), style: AppTextStyles.bodyStrong),
                  Text(money(c.taken), style: AppTextStyles.bodyStrong),
                ]),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('${l.counterSales(formatNumber(c.sales))} · ${l.counterCash(money(c.cash))}',
                  style: AppTextStyles.caption.copyWith(color: softText(context))),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: best > 0 ? (c.taken / best).clamp(0, 1).toDouble() : 0,
                    minHeight: 6,
                    color: AppColors.brandTeal,
                    backgroundColor: AppColors.brandTeal.withValues(alpha: 0.14),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _SaleRow extends StatelessWidget {
  const _SaleRow(this.sale, {required this.by, required this.money, required this.withDate});
  final CounterSale sale;
  final String? by;
  final String Function(double) money;
  final bool withDate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CounterSale s = sale;
    final (IconData icon, Color color) = s.cancelled
        ? (Icons.block_rounded, softText(context))
        : s.isUnpaid
            ? (Icons.hourglass_empty_rounded, AppColors.warning)
            : (Icons.check_rounded, AppColors.positive);
    return RqListRow(
      leading: RqIconTile(icon: icon, color: color),
      title: s.items.isEmpty
          ? isolateText(s.number)
          : isolateText(
              s.items.map((i) => i.quantity == 1 ? i.name : '${formatNumber(i.quantity)} × ${i.name}').join(', ')),
      subtitle: <String>[
        if (withDate) formatDateTime(s.at) else formatTime(s.at),
        if (by != null) l.stockBy(isolateText(by!)),
        if (s.customer != null) isolateText(s.customer!),
      ].join(' · '),
      trailingText: s.cancelled
          ? l.ordersViewCancelled
          : s.isUnpaid
              ? l.tillPayLater
              : money(s.paid),
      onTap: () => context.push('/orders/${s.orderId}'),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => RqCard(
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[if (i > 0) const RqRowDivider(startInset: 68), rows[i]],
        ]),
      );
}
