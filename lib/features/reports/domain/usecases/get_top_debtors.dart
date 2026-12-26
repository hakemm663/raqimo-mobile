import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

/// Customers who owe the most, worst-first — the home "Owed to you" list.
class GetTopDebtors implements UseCase<List<TopDebtor>, int> {
  const GetTopDebtors(this._repository);
  final ReportsRepository _repository;

  @override
  Future<Either<Failure, List<TopDebtor>>> call(int limit) =>
      _repository.getTopDebtors(limit: limit);
}
