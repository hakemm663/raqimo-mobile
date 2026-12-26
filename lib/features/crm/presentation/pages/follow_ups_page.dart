import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
import '../widgets/crm_parts.dart';
import '../widgets/crm_sheets.dart';

/// The call list: who was forgotten, who is due today, who comes next.
class FollowUpsPage extends StatelessWidget {
  const FollowUpsPage({super.key});
  static const String routeName = '/follow-ups';

  @override
  Widget build(BuildContext context) => BlocProvider<FollowUpsCubit>(
        create: (_) => getIt<FollowUpsCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'followups', 'crm'},
            onNews: () => ctx.read<FollowUpsCubit>().load(quiet: true),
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
  /// Ticked in this visit: they leave the list at once and fill the ring.
  final Set<String> _done = <String>{};

  FollowUpsCubit get _cubit => context.read<FollowUpsCubit>();

  Future<void> _tick(CrmActivity a) async {
    setState(() => _done.add(a.id));
    final bool ok = await completeActivity(context, a);
    if (!mounted) return;
    if (!ok) return setState(() => _done.remove(a.id));
    await _cubit.load(quiet: true);
  }

  Future<void> _later(CrmActivity a) async {
    if (await showReschedule(context, a) && mounted) await _cubit.load(quiet: true);
  }

  Future<void> _open(CrmActivity a) async {
    await context.push(a.dealId != null ? '/deals/${a.dealId}' : '/people/${a.customerId}');
    if (mounted) await _cubit.load(quiet: true);
  }

  Future<void> _add() async {
    if (await showScheduleFollowUp(context) && mounted) await _cubit.load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.crmFollowUps, actions: <Widget>[
        BlocSelector<FollowUpsCubit, LoadState<FollowUpsView>, bool>(
          selector: (LoadState<FollowUpsView> s) => s is LoadDone<FollowUpsView> && s.data.canWrite,
          builder: (_, bool canWrite) => canWrite
              ? RqIconChip(tooltip: l.crmSchedule, onTap: _add, child: const Icon(Icons.add_rounded))
              : const SizedBox.shrink(),
        ),
      ]),
      body: LoadBody<FollowUpsCubit, FollowUpsView>(errorTitle: l.crmFollowUpsError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(FollowUpsView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final FollowUps f = FollowUps(<CrmActivity>[
      for (final CrmActivity a in v.open)
        if (!_done.contains(a.id)) a
    ], DateTime.now());
    final int due = f.overdue.length + f.today.length;
    Widget row(CrmActivity a) => ActivityRow(
          a,
          showWho: true,
          onTap: a.dealId == null && a.customerId == null ? null : () => _open(a),
          onDone: v.canWrite ? () => _tick(a) : null,
          onLater: v.canWrite ? () => _later(a) : null,
        );
    return <Widget>[
      pageBox(RqSegmented(
        segments: <String>[l.crmEveryone, l.crmMine],
        index: _cubit.mine ? 1 : 0,
        onChanged: (int i) => _cubit.show(mine: i == 1),
      )),
      if (due + _done.length > 0) pageBox(_Today(left: due, done: _done.length)),
      if (due == 0 && f.upcoming.isEmpty && _done.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.event_repeat_outlined,
            title: l.crmFollowUpsEmpty,
            message: l.crmFollowUpsEmptyBody,
            actionLabel: v.canWrite ? l.crmSchedule : null,
            onAction: v.canWrite ? _add : null,
          ),
        ),
      for (final (String title, List<CrmActivity> rows) in <(String, List<CrmActivity>)>[
        (l.crmOverdue, f.overdue),
        (l.today, f.today),
        (l.crmUpcoming, f.upcoming),
      ])
        if (rows.isNotEmpty) ...<Widget>[
          pageBox(top: AppSpacing.lg, CrmTitle('$title · ${formatNumber(rows.length)}')),
          pageBox(top: AppSpacing.sm, CrmRows(<Widget>[for (final CrmActivity a in rows) row(a)])),
        ],
    ];
  }
}

/// What is still to do today; the line fills with every tick.
class _Today extends StatelessWidget {
  const _Today({required this.left, required this.done});
  final int left;
  final int done;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(l.crmTodayProgress, style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.xs),
        Text(localDigits(l.crmLeft(left)), style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.md),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: done / (done + left)),
          duration: RqMotion.of(context, RqMotion.fast),
          builder: (_, double value, __) => LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: AppColors.positive,
            backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
      ]),
    );
  }
}
