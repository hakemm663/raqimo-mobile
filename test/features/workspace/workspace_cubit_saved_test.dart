import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';

class _Repo extends Fake implements WorkspaceRepository {
  _Repo(this.answer);
  Either<Failure, WorkspaceAccess> answer;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => answer;
  @override
  Future<Either<Failure, TodayCounters>> today() async => right(const TodayCounters(<String, int>{}));
}

WorkspaceAccess _access(String name) => WorkspaceAccess(
    role: WorkRole.owner, displayName: name, businessName: name, modules: const <String>{}, writable: const <String>{});

WorkspaceCubit _cubit(_Repo live, _Repo saved) => WorkspaceCubit(GetWorkspaceAccess(live), GetTodayCounters(live),
    savedAccess: GetWorkspaceAccess(saved), savedToday: GetTodayCounters(saved));

String _show(OsState<WorkspaceSnapshot> s) => switch (s) {
      OsLoading<WorkspaceSnapshot>() => 'loading',
      OsFailed<WorkspaceSnapshot>() => 'failed',
      OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) => data.access.displayName ?? '',
    };

void main() {
  test('offline start opens with the saved role instead of an error', () async {
    final WorkspaceCubit c = _cubit(_Repo(left(const NetworkFailure())), _Repo(right(_access('saved'))));
    await c.loadFor('a');
    expect(_show(c.state), 'saved');
    await c.close();
  });

  test('another business passes through loading, so no tab keeps old data', () async {
    final WorkspaceCubit c = _cubit(_Repo(right(_access('live'))), _Repo(right(_access('saved'))));
    await c.loadFor('a');
    final List<String> seen = <String>[];
    final sub = c.stream.listen((s) => seen.add(_show(s)));
    await c.loadFor('b');
    await Future<void>.delayed(Duration.zero);
    expect(seen, <String>['loading', 'saved', 'live']);
    await sub.cancel();
    await c.close();
  });
}
