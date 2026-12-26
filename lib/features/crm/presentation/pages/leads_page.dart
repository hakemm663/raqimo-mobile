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

/// People who showed interest and have not bought yet.
class LeadsPage extends StatelessWidget {
  const LeadsPage({super.key});
  static const String routeName = '/leads';

  @override
  Widget build(BuildContext context) => BlocProvider<LeadsCubit>(
        create: (_) => getIt<LeadsCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'leads', 'crm'},
            onNews: () => ctx.read<LeadsCubit>().load(quiet: true),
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

  /// Null shows everyone who may still buy.
  LeadStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  LeadsCubit get _cubit => context.read<LeadsCubit>();

  Future<void> _open(String id) async {
    await context.push('/people/$id');
    if (mounted) await _cubit.load(quiet: true);
  }

  Future<void> _add() async {
    final Contact? c = await showLeadForm(context);
    if (c != null && mounted) await _open(c.id);
  }

  Future<void> _log(Contact c) async {
    final bool ok =
        await showLogContact(context, (customerId: c.id, dealId: null, companyId: c.companyId), about: c.name);
    if (ok && mounted) await _cubit.load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.crmLeads, actions: <Widget>[
        BlocSelector<LeadsCubit, LoadState<LeadsView>, bool>(
          selector: (LoadState<LeadsView> s) => s is LoadDone<LeadsView> && s.data.canWrite,
          builder: (_, bool canWrite) => canWrite
              ? RqIconChip(tooltip: l.crmLeadNew, onTap: _add, child: const Icon(Icons.person_add_alt_outlined))
              : const SizedBox.shrink(),
        ),
      ]),
      body: LoadBody<LeadsCubit, LeadsView>(errorTitle: l.crmLeadsError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(LeadsView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (v.leads.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.person_add_alt_outlined,
            title: l.crmLeadsEmpty,
            message: l.crmLeadsEmptyBody,
            actionLabel: v.canWrite ? l.crmLeadNew : null,
            onAction: v.canWrite ? _add : null,
          ),
        ),
      ];
    }
    final DateTime now = DateTime.now();
    final int cold = v.leads.where((Contact c) => c.isCold(now)).length;
    final String q = _search.text.trim().toLowerCase();
    bool fits(Contact c, LeadStatus? s) => s == null ? c.leadStatus != LeadStatus.unqualified : c.leadStatus == s;
    final List<Contact> shown = <Contact>[
      for (final Contact c in v.leads)
        if (fits(c, _status) && (q.isEmpty || c.matches(q))) c
    ];
    return <Widget>[
      if (cold > 0)
        pageBox(RqCard(
          child: Row(children: <Widget>[
            const RqIconTile(icon: Icons.ac_unit_rounded, color: AppColors.warning),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(localDigits(l.crmLeadsCold(cold)), style: AppTextStyles.body)),
          ]),
        )),
      pageBox(RqSearchField(
        controller: _search,
        hint: l.crmSearchContacts,
        onChanged: (_) => setState(() {}),
        onClear: () => setState(_search.clear),
      )),
      SliverToBoxAdapter(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Row(children: <Widget>[
            for (final LeadStatus? s in <LeadStatus?>[null, ...LeadStatus.values])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: RqChip(
                  label: '${s == null ? l.crmLeadActive : leadStatusLabel(l, s)} · '
                      '${formatNumber(v.leads.where((Contact c) => fits(c, s)).length)}',
                  selected: _status == s,
                  onTap: () => setState(() => _status = s),
                ),
              ),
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
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, int i) => _LeadCard(
              shown[i],
              onTap: () => _open(shown[i].id),
              onLog: v.canWrite ? () => _log(shown[i]) : null,
            ),
          ),
        ),
    ];
  }
}

class _LeadCard extends StatelessWidget {
  const _LeadCard(this.lead, {required this.onTap, this.onLog});
  final Contact lead;
  final VoidCallback onTap;
  final VoidCallback? onLog;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Contact c = lead;
    final DateTime? last = c.lastContactedAt;
    final String about = <String>[
      leadStatusLabel(l, c.leadStatus),
      if (c.source case final String s) sourceLabel(l, s),
      if (c.estimatedValue case final double v)
        formatMoney(v, currencyCode: getIt<BusinessContextCubit>().currencyCode),
    ].join(' · ');
    return RqCard(
      onTap: onTap,
      child: Row(children: <Widget>[
        RqAvatar(name: c.name),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(isolateText(c.name), style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(about, style: AppTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(
              last == null ? l.crmNeverContacted : l.crmLastContact(relativeDay(l, last)),
              style: AppTextStyles.caption.copyWith(color: last == null ? AppColors.warning.ink(context) : null),
            ),
          ]),
        ),
        if (c.phone case final String phone)
          RqIconChip(
            tooltip: l.crmKindCall,
            onTap: () => reach(context, Uri(scheme: 'tel', path: phone.replaceAll(' ', ''))),
            child: const Icon(Icons.phone_outlined),
          ),
        if (onLog != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          RqIconChip(tooltip: l.crmLog, onTap: onLog, child: const Icon(Icons.edit_note_rounded)),
        ],
      ]),
    );
  }
}
