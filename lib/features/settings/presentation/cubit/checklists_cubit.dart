import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/checklist.dart';
import '../../domain/settings_usecases.dart';

typedef ChecklistsView = ({List<Checklist> lists, bool canEdit});

class ChecklistsCubit extends LoadCubit<ChecklistsView> {
  ChecklistsCubit(super.access, this._get, this._save, this._switch, this._delete, this._suggest);

  final GetChecklists _get;
  final SaveChecklist _save;
  final SwitchChecklist _switch;
  final DeleteChecklist _delete;
  final AddSuggestedChecklists _suggest;

  @override
  Future<Either<Failure, ChecklistsView>> fetch(WorkspaceAccess? access) async => (await _get(const NoParams()))
      .map((List<Checklist> lists) => (lists: lists, canEdit: access?.isManager ?? false));

  Future<Failure?> save(Checklist list) async => _then(await _save(list));

  Future<Failure?> delete(String id) async => _then(await _delete(id));

  Future<Either<Failure, int>> addSuggested() async {
    final Either<Failure, int> r = await _suggest(const NoParams());
    if (r.isRight()) await load(quiet: true);
    return r;
  }

  /// The switch moves at once and goes back when the server says no.
  Future<Failure?> setActive(Checklist list, {required bool active}) async {
    _put(list.copyWith(active: active));
    final Failure? f = (await _switch((id: list.id!, active: active))).getLeft().toNullable();
    if (f != null) _put(list);
    return f;
  }

  void _put(Checklist list) {
    if (state case LoadDone<ChecklistsView>(:final ChecklistsView data) when !isClosed) {
      emit(LoadDone<ChecklistsView>((
        lists: <Checklist>[for (final Checklist c in data.lists) c.id == list.id ? list : c],
        canEdit: data.canEdit,
      )));
    }
  }

  Future<Failure?> _then(Either<Failure, Unit> r) async {
    final Failure? f = r.getLeft().toNullable();
    if (f == null) await load(quiet: true);
    return f;
  }
}
