import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/hr_file.dart';
import '../../domain/entities/new_review.dart';
import '../../domain/entities/payslip.dart';
import '../../domain/entities/shift.dart';
import '../../domain/usecases/employee_usecases.dart';
import '../../domain/usecases/payslip_usecases.dart';
import '../../domain/usecases/shift_usecases.dart';
import 'employee_state.dart';

/// Loads one employee for a manager. The record loads first; every section
/// (attendance, leave, tasks, documents, goals, payslips) loads on its own so
/// one failure never blanks the page.
class EmployeeCubit extends Cubit<EmployeePageState> {
  EmployeeCubit(
    this._id, {
    required GetEmployee getEmployee,
    required GetEmployeeAttendance getAttendance,
    required GetEmployeeDocuments getDocuments,
    required GetEmployeeGoals getGoals,
    required GetEmployeeTasks getTasks,
    required GetMyPayslips getPayslips,
    required GetLeave getLeave,
    required UpdateEmployee updateEmployee,
    required ArchiveEmployee archiveEmployee,
    required RestoreEmployee restoreEmployee,
    required DecideLeave decideLeave,
    required GetHrDocumentUrl documentUrl,
    required AddEmployeeDocument addDocument,
    required GetEmployeeReviews getReviews,
    required AddEmployeeReview addReview,
    required GetShifts getShifts,
  })  : _getEmployee = getEmployee,
        _getAttendance = getAttendance,
        _getDocuments = getDocuments,
        _getGoals = getGoals,
        _getTasks = getTasks,
        _getPayslips = getPayslips,
        _getLeave = getLeave,
        _updateEmployee = updateEmployee,
        _archiveEmployee = archiveEmployee,
        _restoreEmployee = restoreEmployee,
        _decideLeave = decideLeave,
        _documentUrl = documentUrl,
        _addDocument = addDocument,
        _getReviews = getReviews,
        _addReview = addReview,
        _getShifts = getShifts,
        super(const EmployeePageLoading());

  final String _id;
  final GetEmployee _getEmployee;
  final GetEmployeeAttendance _getAttendance;
  final GetEmployeeDocuments _getDocuments;
  final GetEmployeeGoals _getGoals;
  final GetEmployeeTasks _getTasks;
  final GetMyPayslips _getPayslips;
  final GetLeave _getLeave;
  final UpdateEmployee _updateEmployee;
  final ArchiveEmployee _archiveEmployee;
  final RestoreEmployee _restoreEmployee;
  final DecideLeave _decideLeave;
  final GetHrDocumentUrl _documentUrl;
  final AddEmployeeDocument _addDocument;
  final GetEmployeeReviews _getReviews;
  final AddEmployeeReview _addReview;
  final GetShifts _getShifts;

  EmployeeData? get _data => switch (state) { EmployeePageReady(:final EmployeeData data) => data, _ => null };

  /// The record, then the attendance that Today and the week rest on.
  Future<void> load() async {
    emit(const EmployeePageLoading());
    final Either<Failure, Employee> r = await _getEmployee(_id);
    if (isClosed) return;
    switch (r) {
      case Left<Failure, Employee>(:final Failure value):
        emit(EmployeePageFailed(value));
      case Right<Failure, Employee>(:final Employee value):
        emit(EmployeePageReady(EmployeeData(employee: value, attendance: const SectionLoading<List<EmployeeDay>>())));
        await _loadAttendance();
    }
  }

  /// Pull to refresh: asks again for the record, the attendance and the [open]
  /// tab. The page stays on screen; the other tabs reload when opened.
  Future<void> refresh(EmployeeTab open) async {
    final Either<Failure, Employee> r = await _getEmployee(_id);
    if (isClosed) return;
    switch (r) {
      case Left<Failure, Employee>(:final Failure value):
        _set(actionError: value);
      case Right<Failure, Employee>(:final Employee value):
        emit(EmployeePageReady(
            EmployeeData(employee: value, attendance: _data?.attendance ?? const SectionLoading<List<EmployeeDay>>())));
        await <Future<void>>[
          _loadAttendance(),
          if (open != EmployeeTab.attendance) reloadTab(open),
        ].wait;
    }
  }

  Future<void> _loadAttendance() async {
    final EmployeeData? d = _data;
    if (d == null) return;
    final String? uid = d.employee.userId;
    if (uid == null) {
      _set(attendance: const SectionReady<List<EmployeeDay>>(<EmployeeDay>[]));
      return;
    }
    final DateTime today = DateTime.now();
    final Either<Failure, List<EmployeeDay>> r =
        await _getAttendance((userId: uid, from: DateTime(today.year, today.month, today.day - 29), to: today));
    if (isClosed) return;
    _set(attendance: _section(r));
  }

  /// Load a tab the first time it opens (or retry after it failed).
  Future<void> openTab(EmployeeTab tab) async {
    final EmployeeData? d = _data;
    if (d == null) return;
    final Section<Object?> current = switch (tab) {
      EmployeeTab.attendance => d.attendance,
      EmployeeTab.leave => d.leave,
      EmployeeTab.tasks => d.tasks,
      EmployeeTab.documents => d.documents,
      EmployeeTab.goals => d.goals,
      EmployeeTab.reviews => d.reviews,
      EmployeeTab.payslips => d.payslips,
    };
    if (current is SectionLoading || current is SectionReady) return;
    await reloadTab(tab);
  }

  Future<void> reloadTab(EmployeeTab tab) async {
    final EmployeeData? d = _data;
    if (d == null) return;
    switch (tab) {
      case EmployeeTab.attendance:
        _set(attendance: const SectionLoading<List<EmployeeDay>>());
        await _loadAttendance();
      case EmployeeTab.leave:
        _set(leave: const SectionLoading<List<LeaveRequest>>());
        await _loadLeave();
      case EmployeeTab.tasks:
        _set(tasks: const SectionLoading<List<WorkTask>>());
        final String? uid = d.employee.userId;
        if (uid == null) {
          _set(tasks: const SectionReady<List<WorkTask>>(<WorkTask>[]));
        } else {
          _set(tasks: _section(await _getTasks(uid)));
        }
      case EmployeeTab.documents:
        _set(documents: const SectionLoading<List<HrDocument>>());
        _set(documents: _section(await _getDocuments(_id)));
      case EmployeeTab.goals:
        _set(goals: const SectionLoading<List<HrGoal>>());
        _set(goals: _section(await _getGoals(_id)));
      case EmployeeTab.reviews:
        _set(reviews: const SectionLoading<List<HrReview>>());
        _set(reviews: _section(await _getReviews(_id)));
      case EmployeeTab.payslips:
        _set(payslips: const SectionLoading<List<Payslip>>());
        _set(payslips: _section(await _getPayslips(_id)));
    }
  }

  Future<void> _loadLeave() async {
    final EmployeeData? d = _data;
    if (d == null) return;
    final String? uid = d.employee.userId;
    final Either<Failure, List<LeaveRequest>> r = await _getLeave(const NoParams());
    if (isClosed) return;
    _set(
      leave: switch (r) {
        Left<Failure, List<LeaveRequest>>(:final Failure value) => SectionFailed<List<LeaveRequest>>(value),
        Right<Failure, List<LeaveRequest>>(:final List<LeaveRequest> value) => SectionReady<List<LeaveRequest>>(
            uid == null ? const <LeaveRequest>[] : value.where((LeaveRequest x) => x.userId == uid).toList()),
      },
    );
  }

  /// Approve or decline a leave request, then show the server's fresh answer.
  Future<void> decideLeave(String leaveId, {required bool approve}) async {
    final EmployeeData? d = _data;
    if (d == null || d.busy) return;
    _set(busy: true, clearActionError: true);
    final Either<Failure, Unit> r = await _decideLeave((id: leaveId, approve: approve));
    if (isClosed) return;
    switch (r) {
      case Left<Failure, Unit>(:final Failure value):
        _set(busy: false, actionError: value);
      case Right<Failure, Unit>():
        _set(busy: false);
        await _loadLeave(); // the fresh status, decided by the server
        await _refreshEmployee(); // the leave balance may have changed
    }
  }

  /// Re-read only the record (e.g. after a leave decision changes a balance),
  /// without disturbing the sections that are already loaded.
  Future<void> _refreshEmployee() async {
    final Either<Failure, Employee> r = await _getEmployee(_id);
    if (isClosed) return;
    if (r case Right<Failure, Employee>(:final Employee value)) _set(employee: value);
  }

  Future<bool> save(EmployeeFields fields) => _apply(() => _updateEmployee((id: _id, fields: fields)));
  Future<bool> archive() => _apply(() => _archiveEmployee(_id));
  Future<bool> restore() => _apply(() => _restoreEmployee(_id));

  Future<bool> _apply(Future<Either<Failure, Employee>> Function() run) async {
    final EmployeeData? d = _data;
    if (d == null || d.busy) return false;
    _set(busy: true, clearActionError: true);
    final Either<Failure, Employee> r = await run();
    if (isClosed) return false;
    return switch (r) {
      Left<Failure, Employee>(:final Failure value) => () {
          _set(busy: false, actionError: value);
          return false;
        }(),
      Right<Failure, Employee>(:final Employee value) => () {
          _set(busy: false, employee: value);
          return true;
        }(),
    };
  }

  /// The shifts a person can be put on.
  Future<Either<Failure, List<Shift>>> shifts() => _getShifts(const NoParams());

  /// Null when it is saved; otherwise why not, for the sheet that is still open.
  Future<Failure?> addDocument(NewHrDocument document) =>
      _add(EmployeeTab.documents, () => _addDocument((employeeId: _id, document: document)));

  Future<Failure?> addReview(NewReview review) =>
      _add(EmployeeTab.reviews, () => _addReview((employeeId: _id, review: review)));

  Future<Failure?> _add(EmployeeTab tab, Future<Either<Failure, Unit>> Function() run) async {
    final Failure? failure = (await run()).getLeft().toNullable();
    // Also after a lost answer: the server may have it, and the list shows it.
    if (!isClosed && (failure == null || failure is NetworkFailure)) unawaited(reloadTab(tab));
    return failure;
  }

  /// A short-lived link to open a document; the page launches it.
  Future<Either<Failure, String>> openDocumentUrl(String documentId) => _documentUrl(documentId);

  static Section<List<T>> _section<T>(Either<Failure, List<T>> r) => switch (r) {
        Left<Failure, List<T>>(:final Failure value) => SectionFailed<List<T>>(value),
        Right<Failure, List<T>>(:final List<T> value) => SectionReady<List<T>>(value),
      };

  void _set({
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
  }) {
    final EmployeeData? d = _data;
    // The person may have left the page while an answer was on its way.
    if (d == null || isClosed) return;
    emit(EmployeePageReady(d.copyWith(
      employee: employee,
      attendance: attendance,
      leave: leave,
      tasks: tasks,
      documents: documents,
      goals: goals,
      reviews: reviews,
      payslips: payslips,
      busy: busy,
      actionError: actionError,
      clearActionError: clearActionError,
    )));
  }
}
