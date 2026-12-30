import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/flow_run.dart';
import '../../domain/entities/workflow.dart';
import 'workflow_text.dart';

/// The steps of a workflow as a small path, first to last. The step where the
/// person decides is amber and named under it.
class FlowPath extends StatelessWidget {
  const FlowPath(this.steps, {super.key});
  final List<FlowStep> steps;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final FlowStep? mine = steps.where((FlowStep s) => s.kind == FlowStepKind.approval).firstOrNull;
    final Color line = Theme.of(context).dividerColor;
    return Semantics(
      label: steps.map((FlowStep s) => s.label.of(l.localeName)).join(', '),
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(children: <Widget>[
          for (int i = 0; i < steps.length; i++) ...<Widget>[
            if (i > 0)
              Flexible(child: Container(constraints: const BoxConstraints(maxWidth: 28), height: 2, color: line)),
            RqIconTile(icon: flowStepIcon(steps[i].kind), color: flowStepColor(steps[i].kind), size: 32),
          ],
        ]),
        if (mine != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l.flowYouDecide(mine.label.of(l.localeName)),
            style: AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context)),
          ),
        ],
      ]),
    );
  }
}

/// One step with its words, joined to the next by a line.
class FlowStepRow extends StatelessWidget {
  const FlowStepRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.last,
    this.meta,
    this.lines = const <String>[],
    super.key,
  });

  FlowStepRow.plan(FlowStep step, String lang, {required this.last, super.key})
      : icon = flowStepIcon(step.kind),
        color = flowStepColor(step.kind),
        title = step.label.of(lang),
        meta = null,
        lines = const <String>[];

  /// A step of a real run: what it found, when, and what the person wrote.
  FlowStepRow.done(RunStep step, AppLocalizations l, {required this.last, super.key})
      : icon = switch (step.state) {
          RunStepState.done => Icons.check_rounded,
          RunStepState.failed => Icons.priority_high_rounded,
          _ => flowStepIcon(step.kind),
        },
        color = switch (step.state) {
          RunStepState.done => AppColors.positive,
          RunStepState.failed || RunStepState.waiting => AppColors.warning,
          RunStepState.skipped => AppColors.darkTextTertiary,
        },
        title = step.label.of(l.localeName),
        meta = '${formatDayMonth(step.at)} · ${formatTime(step.at)}',
        lines = <String>[
          if (step.state == RunStepState.skipped) l.flowSkipped,
          if (step.detail.of(l.localeName).trim().isNotEmpty) localDigits(step.detail.of(l.localeName).trim()),
          if (step.note != null) '“${isolateText(step.note!)}”',
        ];

  final IconData icon;
  final Color color;
  final String title;
  final String? meta;
  final List<String> lines;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Column(children: <Widget>[
            RqIconTile(icon: icon, color: color, size: 32),
            if (!last) Expanded(child: Container(width: 2, color: Theme.of(context).dividerColor)),
          ]),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs, bottom: last ? 0 : AppSpacing.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(title, style: AppTextStyles.bodyStrong),
                if (meta != null) Text(meta!, style: Theme.of(context).textTheme.bodySmall),
                for (final String line in lines)
                  Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: Text(line)),
              ]),
            ),
          ),
        ]),
      );
}
