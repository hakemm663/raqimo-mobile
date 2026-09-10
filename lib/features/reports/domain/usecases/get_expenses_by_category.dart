import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetExpensesByCategoryParams {
  const GetExpensesByCategoryParams({required this.from, required this.to});
  final DateTime from;
  final DateTime to;
}

class GetExpensesByCategory {
  const GetExpensesByCategory(this._repository);
  final ReportsRepository _repository;

  Future<Either<Failure, List<ExpenseByCategory>>> call(
          GetExpensesByCategoryParams params) =>
      _repository.getExpensesByCategory(from: params.from, to: params.to);
}
