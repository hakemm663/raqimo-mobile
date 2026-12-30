import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/shift.dart';

abstract interface class ShiftRepository {
  Future<Either<Failure, List<Shift>>> shifts();

  /// Creates it, or changes the one with the same id.
  Future<Either<Failure, Unit>> save(Shift shift);
  Future<Either<Failure, Unit>> remove(String id);
}
