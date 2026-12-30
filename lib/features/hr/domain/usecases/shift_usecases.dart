import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/shift.dart';
import '../repositories/shift_repository.dart';

class GetShifts implements UseCase<List<Shift>, NoParams> {
  const GetShifts(this._r);
  final ShiftRepository _r;
  @override
  Future<Either<Failure, List<Shift>>> call(NoParams _) => _r.shifts();
}

class SaveShift implements UseCase<Unit, Shift> {
  const SaveShift(this._r);
  final ShiftRepository _r;
  @override
  Future<Either<Failure, Unit>> call(Shift s) async {
    if (s.name.trim().isEmpty) return left(const ValidationFailure('name'));
    if (s.workDays.isEmpty) return left(const ValidationFailure('workDays'));
    return _r.save(s);
  }
}

class RemoveShift implements UseCase<Unit, String> {
  const RemoveShift(this._r);
  final ShiftRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String id) => _r.remove(id);
}
