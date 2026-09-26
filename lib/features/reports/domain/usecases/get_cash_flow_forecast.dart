import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetCashFlowForecastParams {
  const GetCashFlowForecastParams({this.days = 90});
  final int days;
}

/// Expected money-in over the next N days (installments + open invoices).
class GetCashFlowForecast {
  const GetCashFlowForecast(this._repository);
  final ReportsRepository _repository;

  Future<Either<Failure, CashFlowForecast>> call(
          GetCashFlowForecastParams params) =>
      _repository.getCashFlowForecast(days: params.days);
}
