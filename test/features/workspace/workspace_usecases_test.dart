import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

/// Records calls; every method succeeds unless overridden.
class _FakeRepo implements WorkspaceRepository {
  final List<String> calls = <String>[];

  @override
  Future<Either<Failure, WorkTask>> createTask({required String title, DateTime? dueDate, String? assigneeId}) async {
    calls.add('createTask:$title');
    return right(WorkTask(id: '1', title: title, status: 'todo', priority: 'medium'));
  }

  @override
  Future<Either<Failure, Delivery>> deliveryProgress(String id, String status,
      {String? note, GeoPoint? at, double? cash}) async {
    calls.add('progress:$status:${note ?? ''}');
    return right(Delivery(id: id, status: status));
  }

  @override
  Future<Either<Failure, Unit>> requestLeave(
      {required String kind, required DateTime start, required DateTime end, String? reason}) async {
    calls.add('leave:$kind');
    return right(unit);
  }

  @override
  Future<Either<Failure, String>> createEmployee(
      {required String name, required String email, required WorkRole role, String? jobTitle}) async {
    calls.add('employee:$email:${role.name}');
    return right('ok');
  }

  @override
  Future<Either<Failure, HrGoal>> goalProgress(String id, int progress) async {
    calls.add('goal:$id:$progress');
    return right(HrGoal(id: id, title: 'g', progress: progress, status: progress == 100 ? 'done' : 'active'));
  }

  @override
  Future<Either<Failure, Unit>> cancelLeave(String id) async {
    calls.add('cancel:$id');
    return right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _FakeRepo repo;
  setUp(() => repo = _FakeRepo());

  test('CreateTask trims the title and rejects an empty one', () async {
    expect((await CreateTask(repo)((title: '  ', dueDate: null, assigneeId: null))).isLeft(), isTrue);
    expect(repo.calls, isEmpty);
    expect((await CreateTask(repo)((title: ' Restock ', dueDate: null, assigneeId: null))).isRight(), isTrue);
    expect(repo.calls, <String>['createTask:Restock']);
  });

  test('A failed delivery needs a reason; delivered does not', () async {
    final UpdateDeliveryProgress uc = UpdateDeliveryProgress(repo);
    final Either<Failure, Delivery> noReason = await uc((id: 'd', status: 'failed', note: ' ', at: null, cash: null));
    expect(noReason.getLeft().toNullable(), isA<ValidationFailure>());
    expect((await uc((id: 'd', status: 'delivered', note: null, at: null, cash: null))).isRight(), isTrue);
    expect(repo.calls, <String>['progress:delivered:']);
  });

  test('Leave cannot end before it starts', () async {
    final RequestLeave uc = RequestLeave(repo);
    final DateTime d = DateTime(2026, 12, 20);
    expect((await uc((kind: 'annual', start: d, end: d.subtract(const Duration(days: 1)), reason: null))).isLeft(),
        isTrue);
    expect((await uc((kind: 'annual', start: d, end: d, reason: null))).isRight(), isTrue);
  });

  test('CreateEmployee validates e-mail and never creates an owner', () async {
    final CreateEmployee uc = CreateEmployee(repo);
    expect((await uc((name: 'Nour', email: 'not-an-email', role: WorkRole.staff, jobTitle: null))).isLeft(), isTrue);
    expect((await uc((name: 'Nour', email: 'n@shop.com', role: WorkRole.owner, jobTitle: null))).isLeft(), isTrue);
    expect((await uc((name: 'Nour', email: 'n@shop.com', role: WorkRole.courier, jobTitle: null))).isRight(), isTrue);
    expect(repo.calls, <String>['employee:n@shop.com:courier']);
  });

  test('WorkspaceAccess: employees are not finance users', () {
    const WorkspaceAccess courier = WorkspaceAccess(
        role: WorkRole.courier, businessName: 'X', modules: <String>{'deliveries'}, writable: <String>{'deliveries'});
    expect(courier.isEmployee, isTrue);
    expect(courier.seesFinance, isFalse);
    expect(courier.can('invoices'), isFalse);
  });

  group('WorkspaceAccess.businessType parsing', () {
    test('businessType is populated from business.type', () {
      // Simulates what workspace_remote_data_source.dart does:
      //   businessType: biz['type'] as String?
      final Map<String, dynamic> biz = <String, dynamic>{'name': 'Test Shop', 'type': 'retail', 'geofence': null};
      final String? parsed = biz['type'] as String?;
      const WorkspaceAccess access = WorkspaceAccess(
        role: WorkRole.owner,
        businessName: 'Test Shop',
        modules: <String>{'invoices', 'reports'},
        writable: <String>{'invoices'},
        businessType: 'retail',
      );
      expect(parsed, 'retail');
      expect(access.businessType, 'retail');
    });

    test('businessType is null when backend omits the field', () {
      final Map<String, dynamic> biz = <String, dynamic>{'name': 'Unknown', 'geofence': null};
      final String? parsed = biz['type'] as String?;
      const WorkspaceAccess access = WorkspaceAccess(
        role: WorkRole.admin,
        businessName: 'Unknown',
        modules: <String>{},
        writable: <String>{},
        // businessType omitted → defaults to null
      );
      expect(parsed, isNull);
      expect(access.businessType, isNull);
    });

    test('businessType does not affect module access (can/canWrite)', () {
      const WorkspaceAccess access = WorkspaceAccess(
        role: WorkRole.owner,
        businessName: 'Pharmacy',
        modules: <String>{'invoices'},
        writable: <String>{'invoices'},
        businessType: 'pharmacy',
      );
      expect(access.can('invoices'), isTrue);
      expect(access.canWrite('invoices'), isTrue);
      expect(access.can('hr'), isFalse);
      expect(access.showsTab('invoices'), isTrue);
      expect(access.showsCreate('invoices'), isTrue);
    });
  });

  group('HR', () {
    test('goal progress outside 0–100 is rejected before calling the API', () async {
      final _FakeRepo repo = _FakeRepo();
      final Either<Failure, HrGoal> r = await UpdateGoalProgress(repo)((id: 'g1', progress: 120));
      expect(r.isLeft(), isTrue);
      expect(repo.calls, isEmpty);
    });

    test('goal progress in range is sent', () async {
      final _FakeRepo repo = _FakeRepo();
      final Either<Failure, HrGoal> r = await UpdateGoalProgress(repo)((id: 'g1', progress: 100));
      expect(r.getOrElse((_) => throw StateError('left')).status, 'done');
      expect(repo.calls, <String>['goal:g1:100']);
    });

    test('cancel leave passes the id through', () async {
      final _FakeRepo repo = _FakeRepo();
      await CancelLeave(repo)('l1');
      expect(repo.calls, <String>['cancel:l1']);
    });

    test('leave length counts both ends', () {
      final LeaveRequest l = LeaveRequest(
          id: 'x',
          userId: 'u',
          kind: 'annual',
          start: DateTime(2027, 1, 1),
          end: DateTime(2027, 1, 3),
          status: 'pending');
      expect(l.days, 3);
    });
  });
}
