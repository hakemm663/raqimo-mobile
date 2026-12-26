import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/crm.dart';
import '../cubit/crm_cubits.dart';
import '../widgets/crm_labels.dart';
import '../widgets/crm_parts.dart';
import '../widgets/crm_sheets.dart';

/// Every sale the team is working on, and the money expected from it.
class DealsPage extends StatelessWidget {
  const DealsPage({super.key});
  static const String routeName = '/deals';

  @override
  Widget build(BuildContext context) => BlocProvider<DealsCubit>(
        create: (_) => getIt<DealsCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'crm', 'leads'},
            onNews: () => ctx.read<DealsCubit>().load(quiet: true),
            child: const _View(),
          ),
        ),
      );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _search = TextEditingController();

  /// Null shows every open deal.
  DealStage? _stage;
  String? _moving;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  DealsCubit get _cubit => context.read<DealsCubit>();

  Future<void> _open(String id) async {
    await context.push('/deals/$id');
    if (mounted) await _cubit.load(quiet: true);
  }

  Future<void> _add() async {
    final Deal? d = await showDealForm(context);
    if (d != null && mounted) await _open(d.id);
  }

  Future<void> _move(Deal d) async {
    setState(() => _moving = d.id);
    final bool ok = await moveDealTo(context, d, d.stage.next!);
    if (!mounted) return;
    if (ok) await _cubit.load(quiet: true);
    if (mounted) setState(() => _moving = null);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.crmDeals, actions: <Widget>[
        BlocSelector<DealsCubit, LoadState<DealsView>, bool>(
          selector: (LoadState<DealsView> s) => s is LoadDone<DealsView> && s.data.canWrite,
          builder: (_, bool canWrite) => canWrite
              ? RqIconChip(tooltip: l.crmDealNew, onTap: _add, child: const Icon(Icons.add_rounded))
              : const SizedBox.shrink(),
        ),
      ]),
      body: LoadBody<DealsCubit, DealsView>(errorTitle: l.crmDealsError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(DealsView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Widget who = RqSegmented(
      segments: <String>[l.crmEveryone, l.crmMine],
      index: _cubit.mine ? 1 : 0,
      onChanged: (int i) => _cubit.show(mine: i == 1),
    );
    if (v.deals.isEmpty) {
      return <Widget>[
        pageBox(who),
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.handshake_outlined,
            title: l.crmDealsEmpty,
            message: l.crmDealsEmptyBody,
            actionLabel: v.canWrite ? l.crmDealNew : null,
            onAction: v.canWrite ? _add : null,
          ),
        ),
      ];
    }
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    final DateTime now = DateTime.now();
    final Pipeline p = Pipeline(v.deals, currency: currency, now: now);
    final String q = _search.text.trim().toLowerCase();
    final List<Deal> shown = <Deal>[
      for (final Deal d in v.deals)
        if ((_stage == null ? d.stage.isOpen : d.stage == _stage) &&
            (q.isEmpty ||
                <String?>[d.title, d.customerName, d.companyName]
                    .any((String? s) => s?.toLowerCase().contains(q) ?? false)))
          d,
    ];
    final int open = DealStage.open.fold(0, (int n, DealStage s) => n + (p.counts[s] ?? 0));
    return <Widget>[
      pageBox(RqHeroCard(
        label: l.crmExpected,
        amount: formatMoney(p.expected, currencyCode: currency),
        subValues: <RqHeroSubValue>[
          RqHeroSubValue(label: l.crmOpenValue, value: formatMoney(p.open, currencyCode: currency)),
          RqHeroSubValue(label: l.crmWonMonth, value: formatMoney(p.wonThisMonth, currencyCode: currency)),
        ],
      )),
      if (p.otherCurrencies > 0)
        pageBox(
            top: AppSpacing.sm,
            Text(localDigits(l.crmOtherCurrencies(p.otherCurrencies)), style: AppTextStyles.caption)),
      if (p.late > 0)
        pageBox(Row(children: <Widget>[
          const Icon(Icons.schedule_rounded, size: 20, color: AppColors.warning),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: Text(localDigits(l.crmLateDeals(p.late)),
                  style: AppTextStyles.body.copyWith(color: AppColors.warning.ink(context)))),
        ])),
      pageBox(who),
      pageBox(RqSearchField(
        controller: _search,
        hint: l.crmSearchDeals,
        onChanged: (_) => setState(() {}),
        onClear: () => setState(_search.clear),
      )),
      SliverToBoxAdapter(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Row(children: <Widget>[
            RqChip(
                label: '${l.crmOpenAll} · ${formatNumber(open)}',
                selected: _stage == null,
                onTap: () => setState(() => _stage = null)),
            for (final DealStage s in DealStage.values) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              RqChip(
                label: '${stageLabel(l, s)} · ${formatNumber(p.counts[s] ?? 0)}',
                selected: _stage == s,
                onTap: () => setState(() => _stage = s),
              ),
            ],
          ]),
        ),
      ),
      if (shown.isEmpty)
        pageBox(top: AppSpacing.xl, Center(child: Text(l.crmNothingHere, style: AppTextStyles.body)))
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          sliver: SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, int i) => _DealCard(
              shown[i],
              late: shown[i].isLate(now),
              moving: _moving == shown[i].id,
              onTap: () => _open(shown[i].id),
              onMove: v.canWrite && shown[i].stage.isOpen && _moving == null ? () => _move(shown[i]) : null,
            ),
          ),
        ),
    ];
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard(this.deal, {required this.late, required this.moving, required this.onTap, this.onMove});
  final Deal deal;
  final bool late;
  final bool moving;
  final VoidCallback onTap;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Deal d = deal;
    final DealStage? next = d.stage.next;
    final String who = <String>[
      if (d.customerName case final String n) isolateText(n),
      if (d.companyName case final String n) isolateText(n),
    ].join(' · ');
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(isolateText(d.title), style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
        if (who.isNotEmpty) Text(who, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(formatMoney(d.value, currencyCode: d.currency), style: AppTextStyles.title),
            if (d.stage.isOpen && d.expectedClose != null)
              Text(relativeDay(l, d.expectedClose!),
                  style: AppTextStyles.caption.copyWith(color: late ? AppColors.warning.ink(context) : null))
            else if (d.stage == DealStage.won && d.invoiceId == null)
              Text(l.crmNotInvoiced, style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context))),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        StageLine(d.stage),
        const SizedBox(height: AppSpacing.sm),
        Row(children: <Widget>[
          Expanded(
              child: Text(stageLabel(l, d.stage), style: AppTextStyles.caption.copyWith(color: stageColor(d.stage)))),
          if (next != null && (onMove != null || moving))
            Flexible(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: RqButton.secondary(
                  label: next == DealStage.won ? l.crmMarkWon : l.crmMoveTo(stageLabel(l, next)),
                  size: RqButtonSize.small,
                  expand: false,
                  loading: moving,
                  onPressed: onMove,
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}
