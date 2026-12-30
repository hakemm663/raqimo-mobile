import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../../domain/entities/flow_run.dart';
import '../../domain/entities/workflow.dart';
import '../cubit/workflow_cubits.dart';
import '../widgets/flow_path.dart';
import '../widgets/workflow_form.dart';
import '../widgets/workflow_text.dart';

/// What Raqimo does by itself, how far it may go, and what it did.
class WorkflowsPage extends StatelessWidget {
  const WorkflowsPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<WorkflowsCubit>(create: (_) => getIt<WorkflowsCubit>()..load()),
          BlocProvider<FlowRunsCubit>(create: (_) => getIt<FlowRunsCubit>()..load()),
        ],
        child: WorkflowsView(currency: context.read<BusinessContextCubit>().currencyCode),
      );
}

@visibleForTesting
class WorkflowsView extends StatefulWidget {
  const WorkflowsView({required this.currency, super.key});
  final String currency;

  @override
  State<WorkflowsView> createState() => _WorkflowsViewState();
}

class _WorkflowsViewState extends State<WorkflowsView> {
  int _tab = 0;

  void _showFailed() {
    context.read<FlowRunsCubit>().show(RunStatus.failed);
    setState(() => _tab = 1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.flowTitle),
      body: LiveRefresh(
        routes: const <String>{'workflows', 'approvals'},
        onNews: () {
          context.read<WorkflowsCubit>().load(quiet: true);
          context.read<FlowRunsCubit>().load(quiet: true);
        },
        child: Column(children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: RqSegmented(
              segments: <String>[l.flowTabList, l.flowTabLog],
              index: _tab,
              onChanged: (int i) => setState(() => _tab = i),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? LoadBody<WorkflowsCubit, WorkflowsData>(
                    errorTitle: l.flowLoadError,
                    slivers: (WorkflowsData d) => _list(l, d),
                  )
                : const _Activity(),
          ),
        ]),
      ),
    );
  }

  List<Widget> _list(AppLocalizations l, WorkflowsData d) {
    final List<Workflow> all = d.mine.workflows;
    final int failed = all.fold(0, (int n, Workflow w) => n + w.failed);
    final List<Workflow> builtIn = all.where((Workflow w) => w.builtIn).toList();
    return <Widget>[
      if (d.mine.stopped)
        pageBox(RqCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Text(l.flowStopped, style: AppTextStyles.title.copyWith(color: AppColors.warning.ink(context))),
            const SizedBox(height: AppSpacing.xs),
            Text(l.flowStoppedBody),
            const SizedBox(height: AppSpacing.lg),
            const _StopButton(stopped: true),
          ]),
        ))
      else
        pageBox(Text(l.flowIntro, style: Theme.of(context).textTheme.bodySmall)),
      if (failed > 0)
        pageBox(RqCard(
          padding: EdgeInsets.zero,
          child: RqListRow(
            leading: const RqIconTile(icon: Icons.priority_high_rounded, color: AppColors.warning),
            title: localDigits(l.flowNeedYou(failed)),
            subtitle: l.flowNeedYouBody,
            onTap: _showFailed,
          ),
        )),
      for (final Workflow w in all)
        if (!w.builtIn)
          pageBox(_FlowCard(w, stopped: d.mine.stopped, currency: widget.currency, onTap: () => _open(l, d, w))),
      if (builtIn.isNotEmpty)
        pageBox(
          RqGroup(title: l.flowBuiltIn, children: <Widget>[
            for (final Workflow w in builtIn)
              RqListRow(
                leading: RqIconTile(icon: workflowIcon(w.key), color: AppColors.brandBlue),
                title: w.label.of(l.localeName),
                subtitle: workflowAbout(l, w.key),
                onTap: switch (workflowPage(w.key)) {
                  final String page => () => context.push(page),
                  null => null,
                },
              ),
          ]),
          top: AppSpacing.xl,
        ),
      if (!d.mine.stopped) pageBox(const _StopButton(stopped: false), top: AppSpacing.xl),
    ];
  }

  Future<void> _open(AppLocalizations l, WorkflowsData d, Workflow w) async {
    final WorkflowsCubit cubit = context.read<WorkflowsCubit>();
    final bool? saved = await RqSheet.show<bool>(
      context: context,
      title: w.label.of(l.localeName),
      builder: (_) => WorkflowForm(
        workflow: w,
        businessType: d.businessType,
        currency: widget.currency,
        onSave: (FlowSettings s) => cubit.change(w, s),
      ),
    );
    if (saved == true && mounted) AppSnackbar.success(context, l.flowSaved);
  }
}

class _FlowCard extends StatelessWidget {
  const _FlowCard(this.w, {required this.stopped, required this.currency, required this.onTap});
  final Workflow w;
  final bool stopped;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final (String mode, RqStatusTone tone) = stopped ? (l.flowOff, RqStatusTone.neutral) : flowModeText(l, w, currency);
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final TextStyle? late = small?.copyWith(color: AppColors.warning.ink(context));
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(w.label.of(l.localeName), style: AppTextStyles.title),
            RqStatusBadge(label: mode, tone: tone),
          ],
        ),
        if (workflowAbout(l, w.key) case final String about) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(about, style: small),
        ],
        if (w.steps.length > 1) ...<Widget>[const SizedBox(height: AppSpacing.md), FlowPath(w.steps)],
        const SizedBox(height: AppSpacing.md),
        Wrap(spacing: AppSpacing.md, children: <Widget>[
          Text(w.started == 0 ? l.flowMonthNone : localDigits(l.flowMonth(formatNumber(w.started))), style: small),
          if (w.waiting > 0) Text(l.flowMonthWaiting(formatNumber(w.waiting)), style: late),
          if (w.failed > 0) Text(l.flowMonthFailed(formatNumber(w.failed)), style: late),
        ]),
      ]),
    );
  }
}

/// Stops everything after asking once, or starts it again.
class _StopButton extends StatefulWidget {
  const _StopButton({required this.stopped});
  final bool stopped;

  @override
  State<_StopButton> createState() => _StopButtonState();
}

class _StopButtonState extends State<_StopButton> {
  bool _busy = false;

  Future<void> _press() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final WorkflowsCubit cubit = context.read<WorkflowsCubit>();
    final bool stop = !widget.stopped;
    if (stop) {
      final bool? yes = await RqDialog.confirm(
        context: context,
        title: l.flowStopAsk,
        message: l.flowStopBody,
        confirmLabel: l.flowStopAll,
        cancelLabel: l.flowKeep,
      );
      if (yes != true || !mounted) return;
    }
    // The page swaps this button for the other one when the list is read.
    final BuildContext page = Scaffold.of(context).context;
    setState(() => _busy = true);
    final Failure? failure = await cubit.stopAll(stop: stop);
    if (mounted) setState(() => _busy = false);
    if (!page.mounted) return;
    failure == null
        ? AppSnackbar.success(page, stop ? l.flowStoppedDone : l.flowStartedDone)
        : AppSnackbar.error(page, failureText(l, failure));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final VoidCallback? press = _busy ? null : _press;
    return widget.stopped
        ? RqButton.primary(label: l.flowStartAll, icon: Icons.play_arrow_rounded, loading: _busy, onPressed: press)
        : RqButton.secondary(label: l.flowStopAll, icon: Icons.pan_tool_outlined, loading: _busy, onPressed: press);
  }
}

class _Activity extends StatelessWidget {
  const _Activity();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final FlowRunsCubit cubit = context.read<FlowRunsCubit>();
    // Which filter is on changes together with the state.
    final RunStatus? on = context.select((FlowRunsCubit c) => c.status);
    return Column(children: <Widget>[
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
        child: Row(children: <Widget>[
          for (final RunStatus? s in const <RunStatus?>[null, RunStatus.failed, RunStatus.waiting, RunStatus.done])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: RqChip(
                label: s == null ? l.flowAll : runStatusText(l, s).$1,
                selected: on == s,
                onTap: () => cubit.show(s),
              ),
            ),
        ]),
      ),
      Expanded(
        child: LoadBody<FlowRunsCubit, RunsData>(
          errorTitle: l.flowLogError,
          slivers: (RunsData d) => <Widget>[
            if (d.runs.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: RqEmptyState(
                  icon: Icons.history_rounded,
                  title: on == RunStatus.failed ? l.flowLogNoneFailed : l.flowLogEmpty,
                  message: on == null ? l.flowLogEmptyBody : null,
                ),
              )
            else ...<Widget>[
              pageBox(RqCard(
                padding: EdgeInsets.zero,
                child: Column(children: <Widget>[
                  for (int i = 0; i < d.runs.length; i++) ...<Widget>[
                    if (i > 0) const RqRowDivider(startInset: 68),
                    _RunRow(d.runs[i]),
                  ],
                ]),
              )),
              if (d.runs.length < d.total)
                pageBox(RqButton.secondary(
                  label: l.flowMore,
                  loading: d.loadingMore,
                  onPressed: () async {
                    final Failure? f = await cubit.more();
                    if (f != null && context.mounted) AppSnackbar.error(context, failureText(l, f));
                  },
                )),
            ],
          ],
        ),
      ),
    ]);
  }
}

class _RunRow extends StatelessWidget {
  const _RunRow(this.run);
  final FlowRun run;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? outcome = runOutcomeText(l, run.outcome);
    return RqListRow(
      leading: RqIconTile(
        icon: workflowIcon(run.workflow),
        color: switch (run.status) {
          RunStatus.done => AppColors.positive,
          RunStatus.failed || RunStatus.waiting => AppColors.warning,
          RunStatus.running => AppColors.brandBlue,
          RunStatus.stopped => AppColors.darkTextTertiary,
        },
      ),
      title: isolateText(run.title.of(l.localeName)),
      subtitle: <String>[
        '${formatDayMonth(run.updatedAt)} · ${formatTime(run.updatedAt)}',
        // A finished run says how it ended; the others say where they are.
        run.status == RunStatus.done && outcome != null ? outcome : runStatusText(l, run.status).$1,
      ].join(' · '),
      onTap: () async {
        await context.push('/workflows/runs/${run.id}');
        if (context.mounted && context.read<FlowRunsCubit>().state is LoadDone<RunsData>) {
          await context.read<FlowRunsCubit>().load(quiet: true);
        }
      },
    );
  }
}
