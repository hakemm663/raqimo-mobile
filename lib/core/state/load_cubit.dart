import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../features/workspace/domain/entities/workspace_entities.dart';
import '../../features/workspace/domain/usecases/workspace_usecases.dart';
import '../error/failures.dart';
import '../usecases/usecase.dart';

sealed class LoadState<T> {
  const LoadState();
}

class LoadBusy<T> extends LoadState<T> {
  const LoadBusy();
}

class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.failure);
  final Failure failure;
}

class LoadDone<T> extends LoadState<T> {
  const LoadDone(this.data);
  final T data;
}

/// Loads one thing. A quiet reload that fails keeps what is on the screen, and
/// an answer that a newer request has overtaken is dropped.
abstract class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit(this._access) : super(LoadBusy<T>());
  final GetWorkspaceAccess _access;
  int _turn = 0;

  Future<Either<Failure, T>> fetch(WorkspaceAccess? access);

  Future<void> load({bool quiet = false}) async {
    final int turn = ++_turn;
    if (!quiet || state is LoadFailed<T>) emit(LoadBusy<T>());
    final WorkspaceAccess? access = (await _access(const NoParams())).toNullable();
    final Either<Failure, T> r = await fetch(access);
    if (isClosed || turn != _turn) return;
    r.fold(
      (Failure f) {
        if (state is! LoadDone<T>) emit(LoadFailed<T>(f));
      },
      (T data) => emit(LoadDone<T>(data)),
    );
  }
}
