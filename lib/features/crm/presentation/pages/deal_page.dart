import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/crm.dart';
import '../../domain/usecases/crm_usecases.dart';
import '../cubit/crm_cubits.dart';
import '../widgets/crm_labels.dart';
import '../widgets/crm_parts.dart';
import '../widgets/crm_sheets.dart';

/// One deal: where it stands, what comes next and what was said.
class DealPage extends StatelessWidget {
  const DealPage({required this.dealId, super.key});
  final String dealId;

  @override
  Widget build(BuildContext context) => BlocProvider<DealCubit>(
        create: (_) => getIt<DealCubit>(param1: dealId)..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'crm', 'followups'},
            onNews: () => ctx.read<DealCubit>().load(quiet: true),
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
  bool _busy = false;

  /// One change at a time; the page reloads when the server took it.
  Future<void> _run(Future<bool> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    final bool ok = await change();
    if (!mounted) return;
    if (ok) await context.read<DealCubit>().load(quiet: true);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _invoice(Deal d) => _run(() async {
        final AppLocalizations l = AppLocalizations.of(context)!;
        final Either<Failure, String> r = await getIt<InvoiceDeal>()(d.id);
        if (!mounted) return false;
        r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)), (String id) {
          AppSnackbar.success(context, l.crmInvoiceDraft);
          context.push('/invoice/$id');
        });
        return r.isRight();
      });

  Future<void> _delete(Deal d) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool yes = await RqDialog.confirm(
          context: context,
          title: '${l.crmDealDelete}?',
          message: l.crmDealDeleteBody,
          confirmLabel: l.delete,
          cancelLabel: l.cancel,
          destructive: true,
        ) ??
        false;
    if (!yes) return;
    final Either<Failure, Unit> r = await getIt<DeleteDeal>()(d.id);
    if (!mounted) return;
    r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)), (_) => context.pop());
  }

  ActivityLink _link(Deal d) => (customerId: d.customerId, dealId: d.id, companyId: d.companyId);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DealView? v = context.select<DealCubit, DealView?>(
        (DealCubit c) => switch (c.state) { LoadDone<DealView>(:final DealView data) => data, _ => null });
    final Deal? d = v?.deal;
    final bool canWrite = v?.canWrite ?? false;
    return Scaffold(
      appBar: RqAppBar(title: l.crmDeals, actions: <Widget>[
        if (d != null && canWrite)
          RqIconChip(
            tooltip: l.edit,
            onTap: () => _run(() async => await showDealForm(context, deal: d) != null),
            child: const Icon(Icons.edit_outlined),
          ),
      ]),
      bottomNavigationBar: d == null || !canWrite || !d.stage.isOpen
          ? null
          : RqActionBar(
              secondary: RqButton.secondary(
                  label: l.crmFollowUp,
                  onPressed: () => _run(() => showScheduleFollowUp(context, link: _link(d), about: d.title))),
              primary: RqButton.primary(
                  label: l.crmLog, onPressed: () => _run(() => showLogContact(context, _link(d), about: d.title))),
            ),
      body: LoadBody<DealCubit, DealView>(errorTitle: l.crmOpenError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(DealView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Deal d = v.deal;
    final bool late = d.isLate(DateTime.now());
    // The next step has its own card.
    final CrmActivity? next = d.stage.isOpen ? nextStep(v.history) : null;
    final List<CrmActivity> history = <CrmActivity>[
      for (final CrmActivity a in v.history)
        if (a.id != next?.id) a
    ];
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(isolateText(d.title), style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          Text(formatMoney(d.value, currencyCode: d.currency), style: AppTextStyles.metricValue),
          const SizedBox(height: AppSpacing.md),
          StageLine(d.stage),
          const SizedBox(height: AppSpacing.sm),
          Text(
            d.stage.isOpen
                ? '${stageLabel(l, d.stage)} · ${l.crmChanceLabel(formatNumber(d.probability))}'
                : d.stage == DealStage.lost && d.lostReason != null
                    ? '${stageLabel(l, d.stage)}: ${isolateText(d.lostReason!)}'
                    : stageLabel(l, d.stage),
            style: AppTextStyles.body.copyWith(color: stageColor(d.stage)),
          ),
        ]),
      )),
      if (d.stage == DealStage.won)
        pageBox(_Bill(d, canInvoice: v.canInvoice, busy: _busy, onInvoice: () => _invoice(d))),
      if (d.stage.isOpen) ...<Widget>[
        pageBox(top: AppSpacing.lg, CrmTitle(l.crmNextStep)),
        pageBox(
          top: AppSpacing.sm,
          NextStepCard(
            history: v.history,
            empty: l.crmNoNextStep,
            onDone: v.canWrite ? (CrmActivity a) => _run(() => completeActivity(context, a)) : null,
            onLater: v.canWrite ? (CrmActivity a) => _run(() => showReschedule(context, a)) : null,
          ),
        ),
      ],
      if (d.stage.isOpen && v.canPropose)
        pageBox(RqButton.secondary(
          label: l.propForDeal,
          icon: Icons.request_quote_outlined,
          onPressed: () => context.push('/proposals/new', extra: d),
        )),
      if (v.canWrite) ...<Widget>[
        pageBox(top: AppSpacing.lg, CrmTitle(l.crmStageTitle)),
        pageBox(
          top: AppSpacing.sm,
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
            for (final DealStage s in DealStage.values)
              RqChip(
                label: stageLabel(l, s),
                selected: s == d.stage,
                onTap: _busy || s == d.stage ? null : () => _run(() => moveDealTo(context, d, s)),
              ),
          ]),
        ),
      ],
      pageBox(
        top: AppSpacing.lg,
        RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            if (d.customerId != null && d.customerName != null)
              RqListRow(
                leading: RqAvatar(name: d.customerName),
                title: isolateText(d.customerName!),
                onTap: () => context.push('/people/${d.customerId}'),
              ),
            if (d.companyId != null && d.companyName != null) CompanyRow(id: d.companyId!, name: d.companyName!),
            if (d.expectedClose != null)
              FactRow(l.crmExpectedClose, formatDate(d.expectedClose!), color: late ? AppColors.warning : null),
            if (d.stage.isOpen) FactRow(l.crmWeighted, formatMoney(d.weighted, currencyCode: d.currency)),
            if (v.people[d.ownerId] case final String name) FactRow(l.crmOwner, name),
            if (d.source case final String s) FactRow(l.crmSource, sourceLabel(l, s)),
          ]),
        ),
      ),
      if (d.customerPhone case final String phone) pageBox(ReachButtons(phone: phone)),
      pageBox(top: AppSpacing.lg, CrmTitle(l.crmHistory)),
      pageBox(
        top: AppSpacing.sm,
        history.isEmpty
            ? Text(l.crmHistoryEmpty, style: AppTextStyles.body)
            : CrmRows(<Widget>[for (final CrmActivity a in history) ActivityRow(a, by: v.people[a.assigneeId])]),
      ),
      if (v.canWrite && d.invoiceId == null)
        pageBox(top: AppSpacing.lg, RqButton.ghost(label: l.crmDealDelete, onPressed: _busy ? null : () => _delete(d))),
    ];
  }
}

class _Bill extends StatelessWidget {
  const _Bill(this.deal, {required this.canInvoice, required this.busy, required this.onInvoice});
  final Deal deal;
  final bool canInvoice;
  final bool busy;
  final VoidCallback onInvoice;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? invoice = deal.invoiceId;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(
            invoice != null
                ? l.crmWonBilled
                : canInvoice
                    ? l.crmWonBill
                    : l.crmWonAsk,
            style: AppTextStyles.body),
        if (invoice != null || canInvoice) const SizedBox(height: AppSpacing.md),
        if (invoice != null)
          RqButton.secondary(label: l.crmOpenInvoice, onPressed: () => context.push('/invoice/$invoice'))
        else if (canInvoice)
          RqButton.primary(label: l.crmCreateInvoice, loading: busy, onPressed: onInvoice),
      ]),
    );
  }
}
