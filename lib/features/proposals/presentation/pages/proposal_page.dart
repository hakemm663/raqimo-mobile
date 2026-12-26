import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/business/business_context.dart';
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
import '../../../../core/utils/share_origin.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/presentation/widgets/crm_parts.dart';
import '../../domain/entities/proposal.dart';
import '../../domain/repositories/proposal_repository.dart' show ProposalMove;
import '../../domain/usecases/proposal_usecases.dart';
import '../cubit/proposal_cubits.dart';
import '../widgets/proposal_parts.dart';

/// One proposal and its next step: send it, write down the answer, invoice it.
class ProposalPage extends StatelessWidget {
  const ProposalPage({required this.proposalId, super.key});
  final String proposalId;

  @override
  Widget build(BuildContext context) => BlocProvider<ProposalCubit>(
        create: (_) => getIt<ProposalCubit>(param1: proposalId)..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'proposals'},
            onNews: () => ctx.read<ProposalCubit>().load(quiet: true),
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
  Future<T?> _run<T>(Future<Either<Failure, T>> Function() change) async {
    if (_busy) return null;
    setState(() => _busy = true);
    final Either<Failure, T> r = await change();
    if (!mounted) return null;
    r.fold((Failure f) => AppSnackbar.error(context, failureText(AppLocalizations.of(context)!, f)), (_) {});
    if (r.isRight()) await context.read<ProposalCubit>().load(quiet: true);
    if (mounted) setState(() => _busy = false);
    return r.toNullable();
  }

  Future<void> _move(Proposal p, ProposalMove move) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Proposal? done = await _run(() => getIt<MoveProposal>()(p.id, move));
    if (done == null || !mounted) return;
    AppSnackbar.success(
        context,
        switch (move) {
          ProposalMove.send => l.propMarkedSent,
          ProposalMove.accept => l.propMarkedAccepted,
          ProposalMove.reject => l.propMarkedDeclined,
        });
  }

  /// Opens WhatsApp or the share sheet with the text; the person sends it.
  /// Only they know whether they did, so a draft asks before it counts as sent.
  Future<void> _send(Proposal p, {required bool canWrite}) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String text = proposalMessage(
        l,
        p,
        switch (getIt<BusinessContextCubit>().state) {
          BusinessContextLoaded(:final String businessName) => businessName,
          _ => '',
        });
    if (p.customerPhone case final String phone) {
      if (!await reach(context, whatsAppUri(text, phone: phone))) return;
    } else {
      await Share.share(text, sharePositionOrigin: shareOrigin(context));
    }
    if (!mounted || !canWrite || p.status != ProposalStatus.draft) return;
    final bool sent = await RqDialog.confirm(
          context: context,
          title: l.propDidSend,
          message: l.propDidSendBody,
          confirmLabel: l.propMarkSent,
          cancelLabel: l.propNotYet,
        ) ??
        false;
    if (sent && mounted) await _move(p, ProposalMove.send);
  }

  Future<void> _invoice(Proposal p) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? id = await _run(() => getIt<InvoiceProposal>()(p.id));
    if (id == null || !mounted) return;
    AppSnackbar.success(context, l.propInvoiced);
    await context.push('/invoice/$id');
  }

  Future<void> _edit(Proposal p) async {
    await context.push('/proposals/new', extra: p);
    if (mounted) await context.read<ProposalCubit>().load(quiet: true);
  }

  Future<void> _delete(Proposal p) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool yes = await RqDialog.confirm(
          context: context,
          title: l.propDeleteAsk,
          message: l.propDeleteBody(isolateText(p.number)),
          confirmLabel: l.delete,
          cancelLabel: l.cancel,
          destructive: true,
        ) ??
        false;
    if (!yes) return;
    final Either<Failure, Unit> r = await getIt<DeleteProposal>()(p.id);
    if (!mounted) return;
    r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)), (_) => context.pop());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ProposalView? v = context.select<ProposalCubit, ProposalView?>(
        (ProposalCubit c) => switch (c.state) { LoadDone<ProposalView>(:final ProposalView data) => data, _ => null });
    return Scaffold(
      appBar: RqAppBar(title: v == null ? l.propTitle : v.proposal.number, actions: <Widget>[
        if (v != null && v.canWrite && v.proposal.status == ProposalStatus.draft)
          RqIconChip(tooltip: l.edit, onTap: () => _edit(v.proposal), child: const Icon(Icons.edit_outlined))
        else if (v != null)
          RqIconChip(
            tooltip: l.propShare,
            onTap: () => _send(v.proposal, canWrite: v.canWrite),
            child: const Icon(Icons.ios_share_rounded),
          ),
      ]),
      bottomNavigationBar: v == null ? null : _bar(l, v),
      body: LoadBody<ProposalCubit, ProposalView>(errorTitle: l.propOpenError, slivers: _slivers),
    );
  }

  Widget? _bar(AppLocalizations l, ProposalView v) {
    final Proposal p = v.proposal;
    return switch (p.status) {
      ProposalStatus.draft when v.canWrite => RqActionBar(
          secondary:
              RqButton.secondary(label: l.propMarkSent, onPressed: _busy ? null : () => _move(p, ProposalMove.send)),
          primary: RqButton.primary(label: l.propSend, loading: _busy, onPressed: () => _send(p, canWrite: true)),
        ),
      ProposalStatus.sent when v.canWrite => RqActionBar(
          secondary: RqButton.secondary(
              label: l.propClientDeclined, onPressed: _busy ? null : () => _move(p, ProposalMove.reject)),
          primary: RqButton.primary(
              label: l.propClientAccepted, loading: _busy, onPressed: () => _move(p, ProposalMove.accept)),
        ),
      ProposalStatus.accepted when v.canInvoice => RqActionBar(
          primary: RqButton.primary(label: l.propCreateInvoice, loading: _busy, onPressed: () => _invoice(p))),
      ProposalStatus.converted when p.invoiceId != null && v.canInvoice => RqActionBar(
          primary:
              RqButton.primary(label: l.propOpenInvoice, onPressed: () => context.push('/invoice/${p.invoiceId}'))),
      _ => null,
    };
  }

  List<Widget> _slivers(ProposalView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Proposal p = v.proposal;
    String money(double amount) => formatMoney(amount, currencyCode: p.currency);
    final String? deadline = proposalDeadline(l, p);
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(isolateText(p.title), style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          Text(money(p.total), style: AppTextStyles.metricValue),
          Text(l.propVatHint, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.md),
          RqSteps(done: p.status.steps, of: 4, color: proposalStatusColor(p.status)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            <String>[proposalStatusLabel(l, p.status), if (deadline != null) deadline].join(' · '),
            style: AppTextStyles.body.copyWith(color: proposalStatusColor(p.status)),
          ),
        ]),
      )),
      if (p.status == ProposalStatus.accepted && !v.canInvoice)
        pageBox(Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.brandBlue),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l.propAskInvoice, style: AppTextStyles.body)),
        ])),
      if (p.customerId != null || p.dealId != null)
        pageBox(CrmRows(<Widget>[
          if (p.customerId != null)
            RqListRow(
              leading: RqAvatar(name: p.customerName),
              title: isolateText(p.customerName ?? ''),
              onTap: () => context.push('/people/${p.customerId}'),
            ),
          if (p.dealId != null)
            RqListRow(
              leading: const RqIconTile(icon: Icons.handshake_outlined, color: AppColors.brandBlue),
              title: isolateText(p.dealTitle ?? ''),
              onTap: () => context.push('/deals/${p.dealId}'),
            ),
        ])),
      pageBox(top: AppSpacing.lg, CrmTitle(l.propWork)),
      pageBox(top: AppSpacing.sm, _Lines(p)),
      if (p.notes case final String n) ...<Widget>[
        pageBox(top: AppSpacing.lg, CrmTitle(l.propNotes)),
        pageBox(top: AppSpacing.sm, RqCard(child: Text(isolateText(n), style: AppTextStyles.body))),
      ],
      pageBox(top: AppSpacing.lg, CrmTitle(l.propDates)),
      pageBox(
        top: AppSpacing.sm,
        RqCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(children: <Widget>[
            FactRow(l.propCreated, formatDate(p.createdAt)),
            if (p.validUntil case final DateTime d) FactRow(l.propValidUntil, formatDate(d)),
            if (p.sentAt case final DateTime d) FactRow(l.propSentOn, formatDate(d)),
            if (p.answeredAt case final DateTime d) FactRow(l.propAnswered, formatDate(d)),
          ]),
        ),
      ),
      if (v.canDelete && p.status == ProposalStatus.draft)
        pageBox(top: AppSpacing.lg, RqButton.ghost(label: l.propDelete, onPressed: _busy ? null : () => _delete(p))),
    ];
  }
}

class _Lines extends StatelessWidget {
  const _Lines(this.proposal);
  final Proposal proposal;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Proposal p = proposal;
    String money(double v) => formatMoney(v, currencyCode: p.currency);
    return RqCard(
      child: Column(children: <Widget>[
        for (final ProposalLine line in p.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(isolateText(line.description), style: AppTextStyles.bodyStrong),
                  Text(lineMath(line, p.currency), style: AppTextStyles.caption),
                ]),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(money(line.total), style: AppTextStyles.bodyStrong),
            ]),
          ),
        const Divider(height: AppSpacing.lg),
        if (p.discount > 0) ...<Widget>[
          _Sum(l.propSubtotal, money(p.subtotal)),
          _Sum(l.propDiscount, isolateText(money(-p.discount))),
        ],
        _Sum(l.propTotal, money(p.total), strong: true),
      ]),
    );
  }
}

class _Sum extends StatelessWidget {
  const _Sum(this.label, this.value, {this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(children: <Widget>[
          Expanded(child: Text(label, style: strong ? AppTextStyles.bodyStrong : AppTextStyles.body)),
          const SizedBox(width: AppSpacing.md),
          Text(value, style: strong ? AppTextStyles.title : AppTextStyles.body),
        ]),
      );
}
