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
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/crm.dart';
import '../../domain/usecases/company_usecases.dart';
import '../cubit/company_cubits.dart';
import '../widgets/crm_labels.dart';
import '../widgets/crm_parts.dart';
import '../widgets/crm_sheets.dart';

/// One company: its people, its deals, what comes next and what was said.
class CompanyPage extends StatelessWidget {
  const CompanyPage({required this.companyId, super.key});
  final String companyId;

  @override
  Widget build(BuildContext context) => BlocProvider<CompanyCubit>(
        create: (_) => getIt<CompanyCubit>(param1: companyId)..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'crm', 'leads', 'followups'},
            onNews: () => ctx.read<CompanyCubit>().load(quiet: true),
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

  void _say(String text, {bool bad = false}) =>
      RqToast.show(context, text, variant: bad ? RqToastVariant.error : RqToastVariant.success);

  /// One change at a time; what it changed is read again.
  Future<void> _run(Future<bool> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    final bool ok = await change();
    if (!mounted) return;
    if (ok) await context.read<CompanyCubit>().load(quiet: true);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) await context.read<CompanyCubit>().load(quiet: true);
  }

  Future<bool> _addPerson(Company c) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? known = await RqSheet.show<bool>(
      context: context,
      title: l.coAddPerson,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        RqListRow(
          leading: const RqIconTile(icon: Icons.person_add_alt_outlined, color: AppColors.brandTeal),
          title: l.coNewPerson,
          subtitle: l.coNewPersonHint,
          onTap: () => Navigator.of(ctx).pop(false),
        ),
        RqListRow(
          leading: const RqIconTile(icon: Icons.person_search_outlined, color: AppColors.brandBlue),
          title: l.coKnownPerson,
          subtitle: l.coKnownPersonHint,
          onTap: () => Navigator.of(ctx).pop(true),
        ),
      ]),
    );
    if (known == null || !mounted) return false;
    final Contact? p = known ? await pickContact(context) : await showLeadForm(context, company: c.name);
    if (p == null || !mounted) return false;
    final Either<Failure, Unit> r = await getIt<AddPersonToCompany>()(p.id, c);
    if (!mounted) return false;
    r.fold((Failure f) => _say(failureText(l, f), bad: true), (_) => _say(l.coLinked(isolateText(c.name))));
    return r.isRight();
  }

  Future<void> _delete(Company c) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: '${l.coDelete}?',
      message: l.coDeleteBody,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes != true || !mounted) return;
    setState(() => _busy = true);
    final Either<Failure, Unit> r = await getIt<DeleteCompany>()(c.id);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((Failure f) => _say(failureText(l, f), bad: true), (_) {
      _say(l.coDeleted);
      context.pop();
    });
  }

  Future<bool> _newDeal(CompanyAccount a) async =>
      await showDealForm(context, company: a.company, person: a.onlyPerson) != null;

  ActivityLink _link(CompanyAccount a) => (customerId: a.onlyPerson?.id, dealId: null, companyId: a.company.id);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CompanyView? v = context.select<CompanyCubit, CompanyView?>(
        (CompanyCubit c) => switch (c.state) { LoadDone<CompanyView>(:final CompanyView data) => data, _ => null });
    final CompanyAccount? a = v?.account;
    final bool canWrite = v?.canWrite ?? false;
    return Scaffold(
      appBar: RqAppBar(title: a == null ? '' : isolateText(a.company.name), actions: <Widget>[
        if (a != null && canWrite)
          RqIconChip(
            tooltip: l.edit,
            onTap: () => _run(() async => await showCompanyForm(context, company: a.company) != null),
            child: const Icon(Icons.edit_outlined),
          ),
      ]),
      bottomNavigationBar: a == null || !canWrite
          ? null
          : RqActionBar(
              secondary: RqButton.secondary(
                label: l.crmLog,
                onPressed: _busy ? null : () => _run(() => showLogContact(context, _link(a), about: a.company.name)),
              ),
              primary: RqButton.primary(label: l.crmDealNew, onPressed: _busy ? null : () => _run(() => _newDeal(a))),
            ),
      body: LoadBody<CompanyCubit, CompanyView>(errorTitle: l.crmOpenError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(CompanyView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CompanyAccount a = v.account;
    final Company c = a.company;
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    final CrmActivity? next = nextStep(a.history);
    final List<CrmActivity> history = <CrmActivity>[
      for (final CrmActivity x in a.history)
        if (x.id != next?.id) x
    ];
    final String about = <String>[
      if (c.industry case final String s) isolateText(s),
      if (c.city case final String s) isolateText(s),
    ].join(' · ');
    final Uri? site = c.website == null ? null : websiteLink(c.website!);
    final TextStyle? quiet = Theme.of(context).textTheme.bodySmall;
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Row(children: <Widget>[
            RqIconTile(initials: initialsOf(c.name), color: AppColors.brandTeal, size: 56),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(isolateText(c.name), style: AppTextStyles.title),
                if (about.isNotEmpty) Text(about, style: quiet),
              ]),
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          Wrap(spacing: AppSpacing.xxl, runSpacing: AppSpacing.md, children: <Widget>[
            _Figure(l.coDealsCount(c.openDeals), formatMoney(c.openValue, currencyCode: currency), AppColors.brandBlue),
            _Figure(l.crmStageWon, formatMoney(c.wonValue, currencyCode: currency), AppColors.positive),
          ]),
          if (c.phone != null || c.email != null || site != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            ReachButtons(phone: c.phone, email: c.email, website: site),
          ],
        ]),
      )),
      pageBox(top: AppSpacing.xl, _Title(l.crmNextStep)),
      pageBox(
        top: AppSpacing.sm,
        NextStepCard(
          history: a.history,
          empty: l.coNoNext,
          onDone: v.canWrite ? (CrmActivity x) => _run(() => completeActivity(context, x)) : null,
          onLater: v.canWrite ? (CrmActivity x) => _run(() => showReschedule(context, x)) : null,
        ),
      ),
      if (v.canWrite)
        pageBox(
          top: AppSpacing.sm,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RqButton.ghost(
              label: l.crmSchedule,
              icon: Icons.event_outlined,
              size: RqButtonSize.small,
              expand: false,
              onPressed: _busy ? null : () => _run(() => showScheduleFollowUp(context, link: _link(a), about: c.name)),
            ),
          ),
        ),
      pageBox(
        top: AppSpacing.lg,
        RqGroup(title: l.coPeople, children: <Widget>[
          if (a.people.isEmpty)
            Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.coNoPeople, style: AppTextStyles.body)),
          for (final Contact p in a.people)
            RqListRow(
              leading: RqAvatar(name: p.name),
              title: isolateText(p.name),
              subtitle: '${contactStatus(l, p)} · '
                  '${p.lastContactedAt == null ? l.crmNeverContacted : l.crmLastContact(relativeDay(l, p.lastContactedAt!))}',
              onTap: () => _open('/people/${p.id}'),
            ),
          if (v.canWrite)
            RqListRow(
              leading: const RqIconTile(icon: Icons.person_add_alt_outlined, color: AppColors.brandBlue),
              title: l.coAddPerson,
              showChevron: false,
              onTap: () => _run(() => _addPerson(c)),
            ),
        ]),
      ),
      pageBox(
        top: AppSpacing.xl,
        RqGroup(title: l.crmDeals, children: <Widget>[
          if (a.deals.isEmpty)
            Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.coNoDeals, style: AppTextStyles.body)),
          for (final Deal d in a.deals)
            RqListRow(
              leading: RqIconTile(icon: Icons.handshake_outlined, color: stageColor(d.stage)),
              title: isolateText(d.title),
              subtitle: '${stageLabel(l, d.stage)} · ${formatMoney(d.value, currencyCode: d.currency)}',
              onTap: () => _open('/deals/${d.id}'),
            ),
        ]),
      ),
      if (c.notes case final String n) ...<Widget>[
        pageBox(top: AppSpacing.xl, _Title(l.notes)),
        pageBox(top: AppSpacing.sm, RqCard(child: Text(isolateText(n), style: AppTextStyles.body))),
      ],
      pageBox(top: AppSpacing.xl, _Title(l.crmHistory)),
      pageBox(
        top: AppSpacing.sm,
        history.isEmpty
            ? Text(l.crmHistoryEmpty, style: AppTextStyles.body)
            : CrmRows(<Widget>[for (final CrmActivity x in history) ActivityRow(x)]),
      ),
      if (v.canWrite)
        pageBox(
          top: AppSpacing.xxl,
          RqButton.ghost(
              label: l.coDelete, icon: Icons.delete_outline_rounded, onPressed: _busy ? null : () => _delete(c)),
        ),
    ];
  }
}

/// On one line with the titles of the groups.
class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs), child: CrmTitle(text));
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(value, style: AppTextStyles.title.copyWith(color: color.ink(context))),
          Text(localDigits(label), style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
}
