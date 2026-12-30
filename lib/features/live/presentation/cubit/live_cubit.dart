import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/live_view.dart';
import '../../domain/usecases/get_live_view.dart';

/// [fresh] are the movements that came while the page was open. [old]: there is
/// no connection, so this is the last known state.
typedef LiveData = ({LiveView view, Set<String> fresh, bool old});

class LiveCubit extends LoadCubit<LiveData> {
  LiveCubit(super.access, this._live, {required GetLiveView saved}) : _saved = saved;
  final GetLiveView _live;

  /// Reads the copy on the phone, never the network.
  final GetLiveView _saved;

  /// Everything seen so far. Null before the first answer: nothing is new then.
  Set<String>? _seen;

  @override
  Future<Either<Failure, LiveData>> fetch(WorkspaceAccess? access) async {
    final Either<Failure, LiveView> r = await _live(const NoParams());
    final Failure? failure = r.getLeft().toNullable();
    if (failure != null) {
      if (failure is! NetworkFailure) return r.map(_known);
      return (await _saved(const NoParams())).map((LiveView v) => (view: v, fresh: const <String>{}, old: true));
    }
    return r.map(_known);
  }

  LiveData _known(LiveView v) {
    final Set<String> ids = <String>{for (final LiveMove m in v.moves) m.id};
    final Set<String> fresh = _seen == null ? const <String>{} : ids.difference(_seen!);
    _seen = <String>{...?_seen, ...ids};
    return (view: v, fresh: fresh, old: false);
  }
}
