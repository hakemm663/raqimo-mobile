import '../../../../core/utils/bi_text.dart';
import 'workflow.dart';

/// [stopped] is a run that a newer one replaced; [failed] needs a person.
enum RunStatus { running, waiting, done, stopped, failed }

enum RunStepState { waiting, done, failed, skipped }

/// One time a workflow ran.
class FlowRun {
  const FlowRun({
    required this.id,
    required this.workflow,
    required this.status,
    required this.title,
    required this.updatedAt,
    this.outcome,
    this.subjectType,
    this.subjectId,
    this.conversationId,
    this.steps = const <RunStep>[],
  });

  final String id;
  final String workflow;
  final RunStatus status;
  final BiText title;
  final DateTime updatedAt;
  final String? outcome;
  final String? subjectType;
  final String? subjectId;
  final String? conversationId;

  /// Only when one run is read.
  final List<RunStep> steps;

  bool get open => status == RunStatus.running || status == RunStatus.waiting;

  /// The step a person has to answer now.
  RunStep? get asking {
    for (final RunStep s in steps) {
      if (s.state == RunStepState.waiting && s.kind == FlowStepKind.approval) return s;
    }
    return null;
  }
}

class RunStep {
  const RunStep({
    required this.id,
    required this.kind,
    required this.state,
    required this.label,
    required this.detail,
    required this.at,
    this.note,
  });

  final String id;
  final FlowStepKind kind;
  final RunStepState state;
  final BiText label;
  final BiText detail;
  final DateTime at;

  /// What the person wrote with the answer.
  final String? note;
}

typedef RunList = ({List<FlowRun> runs, int total});
