import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/rq_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_message.dart';

/// Shows the agent's current work status.
///
/// While streaming: "Working…" with an animated dot.
/// After done: "Read N things in Xs". Tap expands to show each step.
class WorkingLine extends StatefulWidget {
  const WorkingLine({
    required this.steps,
    required this.streamStatus,
    super.key,
  });

  final List<AgentStep> steps;
  final ChatStreamStatus streamStatus;

  @override
  State<WorkingLine> createState() => _WorkingLineState();
}

class _WorkingLineState extends State<WorkingLine>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: RqMotion.capsule,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final bool streaming =
        widget.streamStatus == ChatStreamStatus.pending ||
        widget.streamStatus == ChatStreamStatus.streaming;

    final String headlineText = _buildHeadline(l, streaming);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          onTap: widget.steps.isNotEmpty
              ? () => setState(() => _expanded = !_expanded)
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (streaming)
                FadeTransition(
                  opacity: _dotController,
                  child: const Icon(Icons.circle, size: 7, color: AppColors.brandTeal),
                )
              else
                Icon(
                  widget.steps.any((AgentStep s) => s.status == AgentStepStatus.error)
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  size: 14,
                  color: widget.steps.any((AgentStep s) => s.status == AgentStepStatus.error)
                      ? AppColors.warning
                      : AppColors.brandTeal,
                ),
              const SizedBox(width: 6),
              Text(
                headlineText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: streaming ? AppColors.brandTeal : theme.textTheme.bodySmall?.color,
                ),
              ),
              if (widget.steps.isNotEmpty) ...<Widget>[
                const SizedBox(width: 4),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 14,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ],
            ],
          ),
        ),
        if (_expanded && widget.steps.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          ...widget.steps.map((AgentStep s) => _StepRow(step: s)),
        ],
      ],
    );
  }

  String _buildHeadline(AppLocalizations l, bool streaming) {
    if (streaming) {
      // Show label of the running step, or generic "Working…"
      final AgentStep? running = widget.steps.where(
        (AgentStep s) => s.status == AgentStepStatus.running,
      ).firstOrNull;
      return running?.label ?? l.aiWorkingLine;
    }

    // Done: "Read N things in Xs"
    final int count = widget.steps.length;
    if (count == 0) return '';
    final int totalMs = widget.steps.fold(
      0,
      (int acc, AgentStep s) => acc + (s.durationMs ?? 0),
    );
    final double secs = totalMs / 1000;
    final String secsStr = secs < 10 ? secs.toStringAsFixed(1) : secs.toStringAsFixed(0);
    return l.aiReadLine(count, secsStr);
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});
  final AgentStep step;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isError = step.status == AgentStepStatus.error;
    final Color color = isError ? AppColors.warning : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 20, bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isError ? Icons.warning_amber_rounded : _iconFor(step.kind),
            size: 13,
            color: color,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              isError
                  ? '${step.label} — ${AppLocalizations.of(context)!.aiStepFailed}'
                  : step.summary ?? step.label,
              style: theme.textTheme.bodySmall?.copyWith(color: color, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(AgentStepKind kind) => switch (kind) {
        AgentStepKind.read => Icons.search_outlined,
        AgentStepKind.action => Icons.edit_note_outlined,
        AgentStepKind.answer => Icons.auto_awesome_outlined,
      };
}
