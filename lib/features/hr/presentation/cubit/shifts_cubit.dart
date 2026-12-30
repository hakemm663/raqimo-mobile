import 'dart:async';

import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/shift.dart';
import '../../domain/usecases/shift_usecases.dart';

/// The shifts of the business. After a change the server's own list is shown.
class ShiftsCubit extends LoadCubit<List<Shift>> {
  ShiftsCubit(super.access, this._get, this._save, this._remove);
  final GetShifts _get;
  final SaveShift _save;
  final RemoveShift _remove;

  @override
  Future<Either<Failure, List<Shift>>> fetch(WorkspaceAccess? access) => _get(const NoParams());

  /// Null when it is done; otherwise why not.
  Future<Failure?> save(Shift shift) => _change(_save(shift));
  Future<Failure?> remove(String id) => _change(_remove(id));

  Future<Failure?> _change(Future<Either<Failure, Unit>> call) async {
    final Failure? failure = (await call).getLeft().toNullable();
    if (!isClosed && (failure == null || failure is NetworkFailure)) unawaited(load(quiet: true));
    return failure;
  }
}
