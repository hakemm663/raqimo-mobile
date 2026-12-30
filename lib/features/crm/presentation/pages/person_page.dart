import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:go_router/go_router.dart';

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
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../customers/presentation/pages/customer_detail_page.dart';
import '../../domain/entities/crm.dart';
import '../../domain/usecases/crm_usecases.dart';
import '../cubit/crm_cubits.dart';
import '../widgets/consent_card.dart';
import '../widgets/crm_labels.dart';
import '../widgets/crm_parts.dart';
import '../widgets/crm_sheets.dart';

/// One person the business sells to: how to reach them, what comes next and
/// everything that was said.
class PersonPage extends StatelessWidget {
  const PersonPage({required this.personId, super.key});
  final String personId;

  @override
  Widget build(BuildContext context) => BlocProvider<ContactCubit>(
        create: (_) => getIt<ContactCubit>(param1: personId)..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'leads', 'crm', 'followups'},
            onNews: () => ctx.read<ContactCubit>().load(quiet: true),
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

  Future<void> _run(Future<bool> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    final bool ok = await change();
    if (!mounted) return;
    if (ok) await context.read<ContactCubit>().load(quiet: true);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _qualify(Contact c) => _run(() async {
        final AppLocalizations l = AppLocalizations.of(context)!;
        final ({String? dealId})? r = await showQualify(context, c);
        if (r == null || !mounted) return false;
        AppSnackbar.success(context, r.dealId == null ? l.crmQualified : l.crmQualifiedDeal);
        if (r.dealId case final String id) await context.push('/deals/$id');
        return true;
      });

  Future<void> _setStatus(Contact c, LeadStatus s) => _run(() async {
        final Either<Failure, Unit> r = await getIt<SetLeadStatus>()(c.id, s);
        if (!mounted) return false;
        r.fold((Failure f) => AppSnackbar.error(context, failureText(AppLocalizations.of(context)!, f)), (_) {});
        return r.isRight();
      });

  ActivityLink _link(Contact c) => (customerId: c.id, dealId: null, companyId: c.companyId);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ContactView? v = context.select<ContactCubit, ContactView?>(
        (ContactCubit c) => switch (c.state) { LoadDone<ContactView>(:final ContactView data) => data, _ => null });
    final Contact? c = v?.contact;
    final bool canWrite = v?.canWrite ?? false;
    return Scaffold(
      appBar: RqAppBar(title: c == null ? '' : isolateText(c.name), actions: <Widget>[
        if (c != null && canWrite && c.lifecycle == Lifecycle.lead)
          RqIconChip(
            tooltip: l.edit,
            onTap: () => _run(() async => await showLeadForm(context, lead: c) != null),
            child: const Icon(Icons.edit_outlined),
          ),
      ]),
      bottomNavigationBar: c == null || !canWrite
          ? null
          : RqActionBar(
              secondary: RqButton.secondary(
                  label: l.crmFollowUp,
                  onPressed: () => _run(() => showScheduleFollowUp(context, link: _link(c), about: c.name))),
              primary: RqButton.primary(
                  label: l.crmLog, onPressed: () => _run(() => showLogContact(context, _link(c), about: c.name))),
            ),
      body: LoadBody<ContactCubit, ContactView>(errorTitle: l.crmOpenError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(ContactView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Contact c = v.contact;
    final bool lead = c.lifecycle == Lifecycle.lead;
    final bool out = lead && c.leadStatus == LeadStatus.unqualified;
    final DateTime? last = c.lastContactedAt;
    // The next step has its own card.
    final CrmActivity? next = !out ? nextStep(v.history) : null;
    final List<CrmActivity> history = <CrmActivity>[
      for (final CrmActivity a in v.history)
        if (a.id != next?.id) a
    ];
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Row(children: <Widget>[
            RqAvatar(name: c.name, size: 56),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(isolateText(c.name), style: AppTextStyles.title),
                if (c.company case final String n) Text(isolateText(n), style: AppTextStyles.body),
                Text(
                  '${contactStatus(l, c)} · ${last == null ? l.crmNeverContacted : l.crmLastContact(relativeDay(l, last))}',
                  style: AppTextStyles.caption.copyWith(color: last == null ? AppColors.warning.ink(context) : null),
                ),
              ]),
            ),
          ]),
          if (c.phone != null || c.email != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            ReachButtons(phone: c.phone, email: c.email),
          ],
        ]),
      )),
      if (v.canWrite && lead)
        pageBox(Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
          if (out)
            RqButton.secondary(
                label: l.crmBackActive,
                size: RqButtonSize.small,
                expand: false,
                onPressed: _busy ? null : () => _setStatus(c, LeadStatus.contacted))
          else ...<Widget>[
            RqButton.secondary(
                label: l.crmQualify,
                icon: Icons.verified_outlined,
                size: RqButtonSize.small,
                expand: false,
                onPressed: _busy ? null : () => _qualify(c)),
            RqButton.ghost(
                label: l.crmNotFit,
                size: RqButtonSize.small,
                expand: false,
                onPressed: _busy ? null : () => _setStatus(c, LeadStatus.unqualified)),
          ],
        ])),
      if (!out) ...<Widget>[
        pageBox(top: AppSpacing.lg, CrmTitle(l.crmNextStep)),
        pageBox(
          top: AppSpacing.sm,
          NextStepCard(
            history: v.history,
            empty: l.crmNoNextStepLead,
            onDone: v.canWrite ? (CrmActivity a) => _run(() => completeActivity(context, a)) : null,
            onLater: v.canWrite ? (CrmActivity a) => _run(() => showReschedule(context, a)) : null,
          ),
        ),
      ],
      pageBox(
        top: AppSpacing.lg,
        RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            if (c.companyId != null && c.company != null) CompanyRow(id: c.companyId!, name: c.company!),
            if (!lead)
              RqListRow(
                leading: const RqIconTile(icon: Icons.receipt_long_outlined, color: AppColors.brandBlue),
                title: l.crmMoneyRow,
                onTap: () => Navigator.of(context, rootNavigator: true)
                    .push<void>(MaterialPageRoute<void>(builder: (_) => CustomerDetailPage(customerId: c.id))),
              ),
            if (c.phone case final String p) FactRow(l.crmLeadPhone, p),
            if (c.email case final String e) FactRow(l.crmLeadEmail, e),
            if (c.estimatedValue case final double n)
              FactRow(l.crmLeadValue, formatMoney(n, currencyCode: getIt<BusinessContextCubit>().currencyCode)),
            if (c.source case final String s) FactRow(l.crmSource, sourceLabel(l, s)),
            if (v.people[c.ownerId] case final String name) FactRow(l.crmOwner, name),
          ]),
        ),
      ),
      pageBox(top: AppSpacing.lg, ConsentCard(customerId: c.id)),
      if (c.notes case final String n) ...<Widget>[
        pageBox(top: AppSpacing.lg, CrmTitle(l.notes)),
        pageBox(top: AppSpacing.sm, RqCard(child: Text(isolateText(n), style: AppTextStyles.body))),
      ],
      pageBox(top: AppSpacing.lg, CrmTitle(l.crmHistory)),
      pageBox(
        top: AppSpacing.sm,
        history.isEmpty
            ? Text(l.crmHistoryEmpty, style: AppTextStyles.body)
            : CrmRows(<Widget>[for (final CrmActivity a in history) ActivityRow(a, by: v.people[a.assigneeId])]),
      ),
    ];
  }
}
