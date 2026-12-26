import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/decisions_report.dart';
import '../repositories/reports_repository.dart';

/// Optional date window for the cash-flow report. Null range => backend
/// default (year to date).
class CashFlowParams {
  const CashFlowParams({this.from, this.to});
  final DateTime? from;
  final DateTime? to;
}

/// Money in vs money out per month, with a running balance
/// (GET /reports/cash-flow). Every figure comes from Postgres.
class GetCashFlow implements UseCase<List<CashFlowPoint>, CashFlowParams> {
  const GetCashFlow(this._repository);
  final ReportsRepository _repository;

  @override
  Future<Either<Failure, List<CashFlowPoint>>> call(CashFlowParams params) =>
      _repository.getCashFlow(from: params.from, to: params.to);
}
