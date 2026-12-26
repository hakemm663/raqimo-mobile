import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/decisions_report.dart';
import '../repositories/reports_repository.dart';

/// "What to do next": ranked problems the numbers prove for a period, each
/// with the money at stake and one action (GET /reports/decisions).
class GetDecisions implements UseCase<DecisionsReport, String> {
  const GetDecisions(this._repository);
  final ReportsRepository _repository;

  /// [period] is one of: month | 30d | quarter | ytd | all.
  @override
  Future<Either<Failure, DecisionsReport>> call(String period) =>
      _repository.getDecisions(period: period);
}
