import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

/// The monthly income-vs-spend position (burn-rate signal).
class GetMonthlyPosition implements UseCase<MonthlyPosition, NoParams> {
  const GetMonthlyPosition(this._repository);
  final ReportsRepository _repository;

  @override
  Future<Either<Failure, MonthlyPosition>> call(NoParams params) =>
      _repository.getMonthlyPosition();
}
