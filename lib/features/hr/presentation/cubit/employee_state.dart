import '../../../../core/error/failures.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/payslip.dart';

/// The lazy tabs. Each loads its own data the first time it is opened.
enum EmployeeTab { attendance, leave, tasks, documents, goals, reviews, payslips }

/// A single section's load state, so one failure never blanks the page.
sealed class Section<T> {
  const Section();
}

final class SectionIdle<T> extends Section<T> {
  const SectionIdle();
}

final class SectionLoading<T> extends Section<T> {
  const SectionLoading();
}

final class SectionReady<T> extends Section<T> {
  const SectionReady(this.value);
  final T value;
}

final class SectionFailed<T> extends Section<T> {
  const SectionFailed(this.failure);
  final Failure failure;
}

/// Everything shown once the employee record itself has loaded. The record is
/// required; every other part may still be loading or failed on its own.
class EmployeeData {
  const EmployeeData({
    required this.employee,
    this.attendance = const SectionIdle<List<EmployeeDay>>(),
    this.leave = const SectionIdle<List<LeaveRequest>>(),
    this.tasks = const SectionIdle<List<WorkTask>>(),
    this.documents = const SectionIdle<List<HrDocument>>(),
    this.goals = const SectionIdle<List<HrGoal>>(),
    this.reviews = const SectionIdle<List<HrReview>>(),
    this.payslips = const SectionIdle<List<Payslip>>(),
    this.busy = false,
    this.actionError,
  });

  final Employee employee;
  final Section<List<EmployeeDay>> attendance;
  final Section<List<LeaveRequest>> leave;
  final Section<List<WorkTask>> tasks;
  final Section<List<HrDocument>> documents;
  final Section<List<HrGoal>> goals;
  final Section<List<HrReview>> reviews;
  final Section<List<Payslip>> payslips;

  /// An action (edit, archive, approve) is running.
  final bool busy;

  /// The last failed action; shown as a snackbar, the page stays.
  final Failure? actionError;

  EmployeeData copyWith({
    Employee? employee,
    Section<List<EmployeeDay>>? attendance,
    Section<List<LeaveRequest>>? leave,
    Section<List<WorkTask>>? tasks,
    Section<List<HrDocument>>? documents,
    Section<List<HrGoal>>? goals,
    Section<List<HrReview>>? reviews,
    Section<List<Payslip>>? payslips,
    bool? busy,
    Failure? actionError,
    bool clearActionError = false,
  }) =>
      EmployeeData(
        employee: employee ?? this.employee,
        attendance: attendance ?? this.attendance,
        leave: leave ?? this.leave,
        tasks: tasks ?? this.tasks,
        documents: documents ?? this.documents,
        goals: goals ?? this.goals,
        reviews: reviews ?? this.reviews,
        payslips: payslips ?? this.payslips,
        busy: busy ?? this.busy,
        actionError: clearActionError ? null : (actionError ?? this.actionError),
      );
}

sealed class EmployeePageState {
  const EmployeePageState();
}

final class EmployeePageLoading extends EmployeePageState {
  const EmployeePageLoading();
}

final class EmployeePageFailed extends EmployeePageState {
  const EmployeePageFailed(this.failure);
  final Failure failure;
}

final class EmployeePageReady extends EmployeePageState {
  const EmployeePageReady(this.data);
  final EmployeeData data;
}
