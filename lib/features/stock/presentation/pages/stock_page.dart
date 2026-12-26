import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/widgets/product_glyph.dart';
import '../../domain/entities/stock.dart';
import '../../domain/usecases/stock_usecases.dart';
import '../cubit/stock_cubit.dart';
import '../widgets/record_stock_sheet.dart';
import '../widgets/stock_movement_row.dart';

/// What is on the shelf: what to reorder, what expires, and who moved what.
class StockPage extends StatelessWidget {
  const StockPage({super.key});
  static const String routeName = '/stock';

  @override
  Widget build(BuildContext context) => BlocProvider<StockCubit>(
        create: (_) => getIt<StockCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'inventory', 'products', 'orders', 'pos'},
            onNews: () => ctx.read<StockCubit>().load(quiet: true),
            child: const _View(),
          ),
        ),
      );

  @visibleForTesting
  static Widget buildForTest(StockCubit cubit) => BlocProvider<StockCubit>.value(value: cubit, child: const _View());
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  static const int _short = 5;
  bool _allLow = false;
  bool _allBatches = false;

  Future<void> _record([Product? p]) async {
    final StockCubit cubit = context.read<StockCubit>();
    if (await showRecordStock(context, product: p) && !cubit.isClosed) await cubit.load(quiet: true);
  }

  Future<void> _writeOff(StockBatch b) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final StockCubit cubit = context.read<StockCubit>();
    final bool yes = await RqDialog.confirm(
          context: context,
          title: l.stockWriteOffAsk(isolateText(b.productName)),
          message: l.stockWriteOffBody(formatNumber(b.left)),
          confirmLabel: l.stockWriteOff,
          cancelLabel: l.cancel,
          destructive: true,
        ) ??
        false;
    if (!yes) return;
    final Either<Failure, Unit> r = await getIt<WriteOffBatch>()(b.id);
    if (!mounted) return;
    r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)),
        (_) => AppSnackbar.success(context, l.stockSaved));
    if (r.isRight() && !cubit.isClosed) await cubit.load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final StockCubit cubit = context.read<StockCubit>();
    return Scaffold(
      appBar: RqAppBar(title: l.stockTitle, actions: <Widget>[
        BlocSelector<StockCubit, StockState, bool>(
          selector: (StockState s) => s is StockLoaded && s.canWrite,
          builder: (_, bool canWrite) => canWrite
              ? RqIconChip(tooltip: l.stockRecord, onTap: _record, child: const Icon(Icons.add_rounded))
              : const SizedBox.shrink(),
        ),
      ]),
      body: RqRefresh(
        onRefresh: () => cubit.load(quiet: true),
        child: BlocBuilder<StockCubit, StockState>(
          builder: (BuildContext ctx, StockState s) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              ...switch (s) {
                StockLoading() => <Widget>[
                    SliverPadding(
                      padding: AppSpacing.page,
                      sliver: SliverList.separated(
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
                        itemBuilder: (_, int i) => RqSkeleton(height: i == 0 ? 120 : 200, radius: 20),
                      ),
                    ),
                  ],
                StockFailed(:final Failure failure) => <Widget>[
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: RqErrorState(
                          title: l.stockLoadError,
                          message: failureText(l, failure),
                          retryLabel: l.retry,
                          onRetry: cubit.load),
                    ),
                  ],
                StockLoaded() => _loaded(l, cubit, s),
              },
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _loaded(AppLocalizations l, StockCubit cubit, StockLoaded s) {
    Widget box(Widget child) => SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          sliver: SliverToBoxAdapter(child: child),
        );
    final List<Product> low = _allLow ? s.low : s.low.take(_short).toList();
    final List<StockBatch> batches = _allBatches ? s.batches : s.batches.take(_short).toList();
    return <Widget>[
      if (s.counted.isNotEmpty) box(_Shelf(s)),
      if (s.batches.isNotEmpty) ...<Widget>[
        box(_Title(l.stockExpiryTitle,
            more: s.batches.length > _short && !_allBatches ? () => setState(() => _allBatches = true) : null)),
        box(_Rows(<Widget>[
          for (final StockBatch b in batches) _BatchRow(b, onWriteOff: s.canWrite ? () => _writeOff(b) : null),
        ])),
      ],
      if (s.low.isNotEmpty) ...<Widget>[
        box(_Title(l.stockReorder,
            more: s.low.length > _short && !_allLow ? () => setState(() => _allLow = true) : null)),
        box(_Rows(<Widget>[
          for (final Product p in low)
            RqListRow(
              leading: ProductGlyphTile(name: p.name, imageUrl: p.imageUrl, size: 40),
              title: isolateText(p.fullName),
              subtitle: l.stockReorderAt(formatNumber(p.stockQty ?? 0), formatNumber(p.lowStockThreshold ?? 5)),
              showChevron: false,
              trailing: s.canWrite
                  ? RqButton.secondary(
                      label: l.stockReceive, size: RqButtonSize.small, expand: false, onPressed: () => _record(p))
                  : null,
            ),
        ])),
      ],
      if (s.movements.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.inventory_2_outlined,
            title: l.stockEmpty,
            message: l.stockEmptyBody,
            actionLabel: s.canWrite ? l.stockRecord : null,
            onAction: s.canWrite ? _record : null,
          ),
        )
      else ...<Widget>[
        box(_Title(l.stockMoves)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          sliver: SliverList.builder(
            itemCount: s.movements.length,
            itemBuilder: (_, int i) {
              final StockMovement m = s.movements[i];
              final bool newDay = i == 0 || !DateUtils.isSameDay(m.at, s.movements[i - 1].at);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                if (newDay) _Day(m.at),
                StockMovementRow(m, by: s.people[m.byId]),
              ]);
            },
          ),
        ),
        if (s.hasMore) box(RqButton.ghost(label: l.stockOlder, onPressed: cubit.loadOlder)),
      ],
    ];
  }
}

/// The whole shelf on one bar: enough, running low, gone.
class _Shelf extends StatelessWidget {
  const _Shelf(this.s);
  final StockLoaded s;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final int out = s.out, low = s.low.length - out, enough = s.counted.length - s.low.length;
    final Color gone = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35);
    final List<(int, String, Color)> parts = <(int, String, Color)>[
      (enough, l.stockEnough, AppColors.brandTeal),
      (low, l.stockLow, AppColors.warning),
      (out, l.stockOut, gone),
    ];
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text('${l.stockTracked} · ${formatNumber(s.counted.length)}', style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          child: Row(children: <Widget>[
            for (final (int n, _, Color c) in parts)
              if (n > 0)
                Expanded(
                    flex: n, child: Container(height: 12, margin: const EdgeInsetsDirectional.only(end: 2), color: c)),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          for (final (int n, String label, Color c) in parts)
            Expanded(
              child: MergeSemantics(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(formatNumber(n), style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.xs),
                  Row(children: <Widget>[
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(child: Text(label, style: AppTextStyles.caption)),
                  ]),
                ]),
              ),
            ),
        ]),
      ]),
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow(this.batch, {this.onWriteOff});
  final StockBatch batch;
  final VoidCallback? onWriteOff;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final int days = batch.daysLeft(DateTime.now());
    final bool expired = days < 0;
    return RqListRow(
      leading: RqIconTile(icon: Icons.event_busy_outlined, color: days <= 30 ? AppColors.warning : AppColors.brandTeal),
      title: isolateText(batch.productName),
      subtitle: <String>[
        l.stockBatch(isolateText(batch.number ?? '—'), formatNumber(batch.left)),
        if (expired) l.stockExpired else if (days == 0) l.today else l.stockDaysLeft(formatNumber(days)),
      ].join(' · '),
      showChevron: false,
      trailing: onWriteOff == null || !expired
          ? Text(formatDayMonth(batch.expires), style: AppTextStyles.caption)
          : RqButton.secondary(label: l.stockWriteOff, size: RqButtonSize.small, expand: false, onPressed: onWriteOff),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.more});
  final String text;
  final VoidCallback? more;

  @override
  Widget build(BuildContext context) => Row(children: <Widget>[
        Expanded(child: Semantics(header: true, child: Text(text, style: AppTextStyles.title))),
        if (more != null)
          RqButton.ghost(
              label: AppLocalizations.of(context)!.reportsSeeAll,
              size: RqButtonSize.small,
              expand: false,
              onPressed: more),
      ]);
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

class _Day extends StatelessWidget {
  const _Day(this.day);
  final DateTime day;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(
          DateUtils.isSameDay(day, DateTime.now()) ? AppLocalizations.of(context)!.today : formatDate(day),
          style: AppTextStyles.caption,
        ),
      );
}
