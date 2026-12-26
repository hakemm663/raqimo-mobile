import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/projects/domain/entities/project_entities.dart';
import 'package:raqimo/features/projects/domain/repositories/project_repository.dart';
import 'package:raqimo/features/projects/domain/usecases/project_usecases.dart';
import 'package:raqimo/features/projects/presentation/cubit/project_cubits.dart';

// ---------------------------------------------------------------------------
// Hand-made fakes (no mocktail / build_runner)
// ---------------------------------------------------------------------------

class _FakeProjectRepo implements ProjectRepository {
  List<WorkProject>? projectsResult;
  Failure? projectsFailure;

  WorkProjectDetail? detailResult;
  Failure? detailFailure;

  List<CalendarEntry>? calendarResult;
  Failure? calendarFailure;

  @override
  Future<Either<Failure, List<WorkProject>>> projects({String? status}) async =>
      projectsFailure != null ? left(projectsFailure!) : right(projectsResult ?? <WorkProject>[]);

  @override
  Future<Either<Failure, WorkProjectDetail>> projectDetail(String id) async =>
      detailFailure != null ? left(detailFailure!) : right(detailResult!);

  @override
  Future<Either<Failure, List<CalendarEntry>>> calendar({
    required DateTime from,
    required DateTime to,
    bool mine = false,
  }) async =>
      calendarFailure != null ? left(calendarFailure!) : right(calendarResult ?? <CalendarEntry>[]);
}

WorkProject _p(String id) => WorkProject(id: id, name: 'P $id', status: 'active');

void main() {
  group('ProjectsCubit', () {
    test('emits Loaded with projects on success', () async {
      final _FakeProjectRepo repo = _FakeProjectRepo()
        ..projectsResult = <WorkProject>[_p('1'), _p('2')];
      final ProjectsCubit cubit = ProjectsCubit(GetProjects(repo));
      await cubit.load();
      expect(cubit.state, isA<ProjectLoaded<List<WorkProject>>>());
      expect(
          (cubit.state as ProjectLoaded<List<WorkProject>>).data.length, 2);
      await cubit.close();
    });

    test('emits Failed on repo error', () async {
      final _FakeProjectRepo repo = _FakeProjectRepo()
        ..projectsFailure = const NetworkFailure();
      final ProjectsCubit cubit = ProjectsCubit(GetProjects(repo));
      await cubit.load();
      expect(cubit.state, isA<ProjectFailed<List<WorkProject>>>());
      await cubit.close();
    });

    test('filter changes status and reloads', () async {
      final _FakeProjectRepo repo = _FakeProjectRepo()
        ..projectsResult = <WorkProject>[_p('1')];
      final ProjectsCubit cubit = ProjectsCubit(GetProjects(repo));
      cubit.filter('completed');
      await Future<void>.delayed(Duration.zero);
      // After filter, cubit requested 'completed'; result is still the same fake
      expect(cubit.state, isA<ProjectLoaded<List<WorkProject>>>());
      await cubit.close();
    });
  });

  group('ProjectDetailCubit', () {
    test('emits Loaded with detail on success', () async {
      final _FakeProjectRepo repo = _FakeProjectRepo()
        ..detailResult = const WorkProjectDetail(
          id: '1',
          name: 'P 1',
          status: 'active',
          members: <WorkProjectMember>[],
          milestones: <WorkMilestone>[],
        );
      final ProjectDetailCubit cubit = ProjectDetailCubit(GetProjectDetail(repo));
      await cubit.load('1');
      expect(cubit.state, isA<ProjectLoaded<WorkProjectDetail>>());
      await cubit.close();
    });
  });

  group('CalendarCubit', () {
    test('emits Loaded with entries', () async {
      final _FakeProjectRepo repo = _FakeProjectRepo()
        ..calendarResult = <CalendarEntry>[
          CalendarEntry(
            id: 'e1',
            title: 'Review',
            type: 'task',
            start: DateTime(2026, 12, 24),
            status: 'open',
          ),
        ];
      final CalendarCubit cubit = CalendarCubit(GetWorkCalendar(repo));
      await cubit.loadMonth();
      expect(cubit.state, isA<ProjectLoaded<List<CalendarEntry>>>());
      await cubit.close();
    });

    test('GetWorkCalendar returns ValidationFailure when to < from', () async {
      final _FakeProjectRepo repo = _FakeProjectRepo();
      final GetWorkCalendar uc = GetWorkCalendar(repo);
      final Either<Failure, List<CalendarEntry>> r = await uc((
        from: DateTime(2026, 12, 25),
        to: DateTime(2026, 12, 20),
        mine: false,
      ));
      expect(r.isLeft(), isTrue);
      expect((r as Left).value, isA<ValidationFailure>());
    });
  });
}
