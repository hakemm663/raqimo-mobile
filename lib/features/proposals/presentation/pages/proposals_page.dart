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
import '../../domain/entities/proposal.dart';
import '../cubit/proposal_cubits.dart';
import '../widgets/proposal_parts.dart';

/// Every price sent to a client, and which ones still need something.
class ProposalsPage extends StatelessWidget {
  const ProposalsPage({super.key});
  static const String routeName = '/proposals';

  @override
  Widget build(BuildContext context) => BlocProvider<ProposalsCubit>(
        create: (_) => getIt<ProposalsCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'proposals'},
            onNews: () => ctx.read<ProposalsCubit>().load(quiet: true),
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

  /// Null shows all of them.
  ProposalStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _go(String path) async {
    await context.push(path);
    if (mounted) await context.read<ProposalsCubit>().load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.propTitle, actions: <Widget>[
        BlocSelector<ProposalsCubit, LoadState<ProposalsView>, bool>(
          selector: (LoadState<ProposalsView> s) => s is LoadDone<ProposalsView> && s.data.canWrite,
          builder: (_, bool canWrite) => canWrite
              ? RqIconChip(tooltip: l.propNew, onTap: () => _go('/proposals/new'), child: const Icon(Icons.add_rounded))
              : const SizedBox.shrink(),
        ),
      ]),
      body: LoadBody<ProposalsCubit, ProposalsView>(errorTitle: l.propLoadError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(ProposalsView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (v.all.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.request_quote_outlined,
            title: l.propEmpty,
            message: l.propEmptyBody,
            actionLabel: v.canWrite ? l.propNew : null,
            onAction: v.canWrite ? () => _go('/proposals/new') : null,
          ),
        ),
      ];
    }
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    final totals = proposalTotals(v.all, currency);
    final String q = _search.text.trim().toLowerCase();
    final List<Proposal> shown = <Proposal>[
      for (final Proposal p in v.all)
        if ((_status == null || p.status == _status) &&
            (q.isEmpty ||
                <String?>[p.title, p.number, p.customerName].any((String? s) => s?.toLowerCase().contains(q) ?? false)))
          p,
    ];
    return <Widget>[
      pageBox(RqHeroCard(
        label: l.propWaiting,
        amount: formatMoney(totals.waiting, currencyCode: currency),
        subValues: <RqHeroSubValue>[
          RqHeroSubValue(label: l.propSent, value: localDigits(l.propCount(totals.waitingCount))),
          RqHeroSubValue(label: l.propToInvoice, value: formatMoney(totals.toInvoice, currencyCode: currency)),
        ],
      )),
      pageBox(RqSearchField(
        controller: _search,
        hint: l.propSearch,
        onChanged: (_) => setState(() {}),
        onClear: () => setState(_search.clear),
      )),
      SliverToBoxAdapter(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Row(children: <Widget>[
            RqChip(
              label: '${l.propAll} · ${formatNumber(v.all.length)}',
              selected: _status == null,
              onTap: () => setState(() => _status = null),
            ),
            for (final ProposalStatus s in ProposalStatus.values)
              if (v.all.where((Proposal p) => p.status == s).length case final int n when n > 0) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                RqChip(
                  label: '${proposalStatusLabel(l, s)} · ${formatNumber(n)}',
                  selected: _status == s,
                  onTap: () => setState(() => _status = s),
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
            itemBuilder: (_, int i) => _ProposalCard(shown[i], onTap: () => _go('/proposals/${shown[i].id}')),
          ),
        ),
    ];
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard(this.proposal, {required this.onTap});
  final Proposal proposal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Proposal p = proposal;
    final String? deadline = proposalDeadline(l, p);
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(isolateText(p.title), style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(
          '${isolateText(p.customerName ?? l.propNoClient)} · ${isolateText(p.number)}',
          style: AppTextStyles.caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              Text(formatMoney(p.total, currencyCode: p.currency), style: AppTextStyles.title),
              ProposalBadge(p.status),
            ],
          ),
        ),
        if (deadline != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(deadline,
              style: AppTextStyles.caption
                  .copyWith(color: (p.daysLeft(DateTime.now()) ?? 9) <= 2 ? AppColors.warning.ink(context) : null)),
        ],
      ]),
    );
  }
}
