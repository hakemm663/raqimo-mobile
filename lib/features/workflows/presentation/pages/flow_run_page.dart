import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/flow_run.dart';
import '../cubit/workflow_cubits.dart';
import '../widgets/flow_path.dart';
import '../widgets/workflow_text.dart';

/// One time a workflow ran: every step, what it found and who answered.
class FlowRunPage extends StatelessWidget {
  const FlowRunPage({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider<FlowRunCubit>(
        create: (_) => getIt<FlowRunCubit>(param1: id)..load(),
        child: const FlowRunView(),
      );
}

@visibleForTesting
class FlowRunView extends StatelessWidget {
  const FlowRunView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.flowTabLog),
      body: LiveRefresh(
        routes: const <String>{'workflows', 'approvals'},
        onNews: () => context.read<FlowRunCubit>().load(quiet: true),
        child: LoadBody<FlowRunCubit, FlowRun>(
          errorTitle: l.flowRunError,
          slivers: (FlowRun r) => _slivers(context, l, r),
        ),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context, AppLocalizations l, FlowRun r) {
    final (String status, RqStatusTone tone) = runStatusText(l, r.status);
    final String? outcome = runOutcomeText(l, r.outcome);
    final RunStep? asking = r.asking;
    final ({String label, String path})? record = runRecord(l, r);
    return <Widget>[
      pageBox(Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(isolateText(r.title.of(l.localeName)), style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[RqStatusBadge(label: status, tone: tone), if (outcome != null) Text(outcome)],
        ),
      ])),
      if (r.steps.isNotEmpty)
        pageBox(
          RqGroup.form(title: l.flowSteps, children: <Widget>[
            Column(children: <Widget>[
              for (int i = 0; i < r.steps.length; i++) FlowStepRow.done(r.steps[i], l, last: i == r.steps.length - 1),
            ]),
          ]),
          top: AppSpacing.xl,
        ),
      if (asking != null)
        pageBox(
          RqButton.primary(
            label: l.flowAnswer,
            onPressed: () async {
              await context.push('/waiting?card=${asking.id}');
              if (context.mounted) await context.read<FlowRunCubit>().load(quiet: true);
            },
          ),
          top: AppSpacing.xl,
        ),
      if (record != null)
        pageBox(RqButton.secondary(label: record.label, onPressed: () => context.push(record.path)),
            top: AppSpacing.lg),
      if (r.conversationId != null)
        pageBox(RqButton.secondary(
          label: l.flowOpenChat,
          onPressed: () => context.push('/messages/${r.conversationId}'),
        )),
    ];
  }
}
