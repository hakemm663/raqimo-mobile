import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/dashboard_summary.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardSummaryParams {
  final DateTime periodStart;
  final DateTime periodEnd;
  const GetDashboardSummaryParams({required this.periodStart, required this.periodEnd});
}

class GetDashboardSummary implements UseCase<DashboardSummary, GetDashboardSummaryParams> {
  final DashboardRepository _repository;
  const GetDashboardSummary(this._repository);

  @override
  Future<Either<Failure, DashboardSummary>> call(GetDashboardSummaryParams params) {
    return _repository.getSummary(
      periodStart: params.periodStart,
      periodEnd: params.periodEnd,
    );
  }
}
