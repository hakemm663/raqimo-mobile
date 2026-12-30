import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/hr/domain/entities/employee.dart';
import 'package:raqimo/features/hr/domain/entities/hr_file.dart';
import 'package:raqimo/features/hr/domain/entities/new_review.dart';
import 'package:raqimo/features/hr/domain/entities/payslip.dart';
import 'package:raqimo/features/hr/domain/repositories/employee_repository.dart';
import 'package:raqimo/features/hr/domain/repositories/payslip_repository.dart';
import 'package:raqimo/features/hr/domain/repositories/shift_repository.dart';
import 'package:raqimo/features/hr/domain/usecases/employee_usecases.dart';
import 'package:raqimo/features/hr/domain/usecases/payslip_usecases.dart';
import 'package:raqimo/features/hr/domain/usecases/shift_usecases.dart';
import 'package:raqimo/features/hr/presentation/cubit/employee_cubit.dart';
import 'package:raqimo/features/hr/presentation/cubit/employee_state.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

Employee _emp({String? userId = 'u1', String status = 'active', String fullName = 'Mona'}) => Employee(
      id: 'emp1',
      userId: userId,
      employeeCode: 'E1',
      fullName: fullName,
      email: 'm@x.com',
      status: status,
      annualLeaveDays: 21,
      sickLeaveDays: 7,
    );

EmployeeDay _day(int back, {bool missing = false}) {
  final DateTime d = DateTime.now().subtract(Duration(days: back));
  return EmployeeDay(
    date: DateTime(d.year, d.month, d.day),
    clockIn: DateTime(d.year, d.month, d.day, 9),
    clockOut: back == 0 ? null : DateTime(d.year, d.month, d.day, 17),
    workedMinutes: 480,
    breakMinutes: 30,
    missingClockOut: missing,
  );
}

class _FakeEmployeeRepo implements EmployeeRepository {
  Employee record = _emp();
  Failure? attendanceFailure;
  int updateCalls = 0;
  int archiveCalls = 0;

  @override
  Future<Either<Failure, Employee>> employee(String id) async => right(record);

  @override
  Future<Either<Failure, Employee>> archive(String id) async {
    archiveCalls++;
    return right(record = _emp(status: 'archived'));
  }

  @override
  Future<Either<Failure, Employee>> restore(String id) async => right(record = _emp());

  @override
  Future<Either<Failure, Employee>> update(String id, EmployeeFields f) async {
    updateCalls++;
    return right(record = _emp(fullName: f.fullName ?? record.fullName));
  }

  @override
  Future<Either<Failure, List<EmployeeDay>>> attendance(String userId, DateTime from, DateTime to) async =>
      attendanceFailure != null
          ? left(attendanceFailure!)
          : right(<EmployeeDay>[_day(0), _day(1), _day(2, missing: true)]);

  @override
  Future<Either<Failure, List<HrDocument>>> documents(String id) async => right(
      <HrDocument>[HrDocument(id: 'd1', title: 'Contract', category: 'contract', createdAt: DateTime(2026, 1, 1))]);

  @override
  Future<Either<Failure, List<HrGoal>>> goals(String id) async =>
      right(const <HrGoal>[HrGoal(id: 'g1', title: 'Upsell', progress: 40, status: 'active')]);

  @override
  Future<Either<Failure, Unit>> addDocument(String id, NewHrDocument document) async => right(unit);

  @override
  Future<Either<Failure, List<HrReview>>> reviews(String employeeId) async => right(<HrReview>[
        HrReview(
            id: 'r1', period: 'Q4 2026', rating: 4, strengths: 'Kind to customers', createdAt: DateTime(2026, 12, 20))
      ]);

  @override
  Future<Either<Failure, Unit>> addReview(String employeeId, NewReview review) async => right(unit);

  @override
  Future<Either<Failure, List<WorkTask>>> tasks(String userId) async =>
      right(const <WorkTask>[WorkTask(id: 't1', title: 'Pack orders', status: 'todo', priority: 'high')]);
}

class _FakeWorkspaceRepo implements WorkspaceRepository {
  List<LeaveRequest> requests = <LeaveRequest>[
    LeaveRequest(
        id: 'lr1',
        userId: 'u1',
        kind: 'annual',
        start: DateTime(2027, 1, 10),
        end: DateTime(2027, 1, 12),
        status: 'pending'),
    LeaveRequest(
        id: 'lr2',
        userId: 'other',
        kind: 'sick',
        start: DateTime(2027, 1, 1),
        end: DateTime(2027, 1, 1),
        status: 'approved'),
  ];
  int decideCalls = 0;

  @override
  Future<Either<Failure, List<LeaveRequest>>> leave() async => right(requests);

  @override
  Future<Either<Failure, Unit>> decideLeave(String id, bool approve) async {
    decideCalls++;
    requests = requests
        .map((LeaveRequest r) => r.id == id
            ? LeaveRequest(
                id: r.id,
                userId: r.userId,
                kind: r.kind,
                start: r.start,
                end: r.end,
                status: approve ? 'approved' : 'rejected')
            : r)
        .toList();
    return right(unit);
  }

  @override
  Future<Either<Failure, String>> documentUrl(String id) async => right('https://files/$id');

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakePayslipRepo implements PayslipRepository {
  @override
  Future<Either<Failure, List<Payslip>>> myPayslips(String employeeId) async => right(<Payslip>[
        Payslip(
            id: 'p1',
            employeeId: employeeId,
            periodMonth: '2026-11',
            gross: 5000,
            deductions: 500,
            net: 4500,
            createdAt: DateTime(2026, 12, 1),
            paidAt: DateTime(2026, 12, 2))
      ]);
}

EmployeeCubit _build(_FakeEmployeeRepo emp, _FakeWorkspaceRepo ws, _FakePayslipRepo pay) => EmployeeCubit(
      'emp1',
      getEmployee: GetEmployee(emp),
      getAttendance: GetEmployeeAttendance(emp),
      getDocuments: GetEmployeeDocuments(emp),
      getGoals: GetEmployeeGoals(emp),
      getTasks: GetEmployeeTasks(emp),
      getPayslips: GetMyPayslips(pay),
      getLeave: GetLeave(ws),
      updateEmployee: UpdateEmployee(emp),
      archiveEmployee: ArchiveEmployee(emp),
      restoreEmployee: RestoreEmployee(emp),
      decideLeave: DecideLeave(ws),
      documentUrl: GetHrDocumentUrl(ws),
      addDocument: AddEmployeeDocument(emp),
      getReviews: GetEmployeeReviews(emp),
      addReview: AddEmployeeReview(emp),
      getShifts: GetShifts(_Shifts()),
    );

EmployeeData _data(EmployeeCubit c) => (c.state as EmployeePageReady).data;

class _Shifts extends Fake implements ShiftRepository {}

void main() {
  late _FakeEmployeeRepo emp;
  late _FakeWorkspaceRepo ws;
  late _FakePayslipRepo pay;

  setUp(() {
    emp = _FakeEmployeeRepo();
    ws = _FakeWorkspaceRepo();
    pay = _FakePayslipRepo();
  });

  test('load brings the record and the attendance that Today rests on', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    expect(c.state, isA<EmployeePageReady>());
    expect(_data(c).employee.fullName, 'Mona');
    expect(_data(c).attendance, isA<SectionReady<List<EmployeeDay>>>());
    await c.close();
  });

  test('a failed attendance section never blanks the page', () async {
    emp.attendanceFailure = const ServerFailure(code: 'boom');
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    expect(c.state, isA<EmployeePageReady>());
    expect(_data(c).attendance, isA<SectionFailed<List<EmployeeDay>>>());
    await c.close();
  });

  test('tabs load lazily and only once', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    expect(_data(c).goals, isA<SectionIdle<List<HrGoal>>>());
    await c.openTab(EmployeeTab.goals);
    expect(_data(c).goals, isA<SectionReady<List<HrGoal>>>());
    await c.close();
  });

  test('leaving the page while a tab loads does not crash', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    final Future<void> tab = c.openTab(EmployeeTab.goals);
    await c.close();
    await expectLater(tab, completes);
  });

  test('refresh keeps the page and reloads the open tab', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    await c.openTab(EmployeeTab.goals);
    final List<EmployeePageState> seen = <EmployeePageState>[];
    final sub = c.stream.listen(seen.add);
    await c.refresh(EmployeeTab.goals);
    await Future<void>.delayed(Duration.zero);
    expect(seen.whereType<EmployeePageLoading>(), isEmpty);
    expect(_data(c).goals, isA<SectionReady<List<HrGoal>>>());
    await sub.cancel();
    await c.close();
  });

  test('leave shows only this person, approve reloads with the fresh status', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    await c.openTab(EmployeeTab.leave);
    final SectionReady<List<LeaveRequest>> s = _data(c).leave as SectionReady<List<LeaveRequest>>;
    expect(s.value.length, 1); // the other user's request is filtered out
    await c.decideLeave('lr1', approve: true);
    expect(ws.decideCalls, 1);
    final SectionReady<List<LeaveRequest>> after = _data(c).leave as SectionReady<List<LeaveRequest>>;
    expect(after.value.single.status, 'approved');
    expect(_data(c).busy, isFalse);
    await c.close();
  });

  test('save replaces the employee with the server answer', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    final bool ok = await c.save(const EmployeeFields(fullName: 'Mona Khaled'));
    expect(ok, isTrue);
    expect(emp.updateCalls, 1);
    expect(_data(c).employee.fullName, 'Mona Khaled');
    await c.close();
  });

  test('archive flips the record to archived', () async {
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    final bool ok = await c.archive();
    expect(ok, isTrue);
    expect(_data(c).employee.isArchived, isTrue);
    await c.close();
  });

  test('a record with no login has empty attendance and leave', () async {
    emp.record = _emp(userId: null);
    final EmployeeCubit c = _build(emp, ws, pay);
    await c.load();
    await c.openTab(EmployeeTab.leave);
    expect((_data(c).attendance as SectionReady<List<EmployeeDay>>).value, isEmpty);
    expect((_data(c).leave as SectionReady<List<LeaveRequest>>).value, isEmpty);
    await c.close();
  });
}
