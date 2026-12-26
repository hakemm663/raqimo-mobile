import 'package:equatable/equatable.dart';

import '../../workspace/domain/entities/workspace_entities.dart';

/// What starts a checklist.
enum ChecklistTrigger {
  dealWon('deal_won'),
  invoicePaid('invoice_paid'),
  manual('manual');

  const ChecklistTrigger(this.api);
  final String api;
}

enum StepPriority { none, low, medium, high, urgent }

/// One step: it becomes a task for the right person.
class ChecklistStep extends Equatable {
  const ChecklistStep({
    this.title = '',
    this.role,
    this.jobTitle,
    this.condition,
    this.dueDays = 0,
    this.priority = StepPriority.medium,
    this.description,
    this.estimateMinutes,
  });

  final String title;

  /// Null: anyone.
  final WorkRole? role;
  final String? jobTitle;

  /// Set on the website or by the suggested lists; kept as it is here.
  final String? condition;
  final int dueDays;
  final StepPriority priority;
  final String? description;
  final int? estimateMinutes;

  ChecklistStep copyWith({String? title, WorkRole? Function()? role, int? dueDays, StepPriority? priority}) =>
      ChecklistStep(
        title: title ?? this.title,
        role: role == null ? this.role : role(),
        jobTitle: jobTitle,
        condition: condition,
        dueDays: dueDays ?? this.dueDays,
        priority: priority ?? this.priority,
        description: description,
        estimateMinutes: estimateMinutes,
      );

  @override
  List<Object?> get props =>
      <Object?>[title, role, jobTitle, condition, dueDays, priority, description, estimateMinutes];
}

/// The tasks a team gets when a deal is won or an invoice is paid.
class Checklist extends Equatable {
  const Checklist({
    this.id,
    this.name = '',
    this.trigger = ChecklistTrigger.dealWon,
    this.active = true,
    this.steps = const <ChecklistStep>[ChecklistStep()],
  });

  static const int maxSteps = 30;
  static const int maxDays = 365;

  /// Null until it is saved.
  final String? id;
  final String name;
  final ChecklistTrigger trigger;
  final bool active;
  final List<ChecklistStep> steps;

  bool get hasName => name.trim().isNotEmpty;

  /// The first step without a title, or -1.
  int get untitledStep => steps.indexWhere((ChecklistStep s) => s.title.trim().isEmpty);

  bool get canSave => hasName && steps.isNotEmpty && untitledStep < 0;

  Checklist copyWith({String? name, ChecklistTrigger? trigger, bool? active, List<ChecklistStep>? steps}) => Checklist(
        id: id,
        name: name ?? this.name,
        trigger: trigger ?? this.trigger,
        active: active ?? this.active,
        steps: steps ?? this.steps,
      );

  @override
  List<Object?> get props => <Object?>[id, name, trigger, active, steps];
}
