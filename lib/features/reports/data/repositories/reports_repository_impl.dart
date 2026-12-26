import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/entities/fiscal_settings.dart';
import '../../domain/entities/report_summary.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_data_source.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  const ReportsRepositoryImpl(this._remote);
  final ReportsRemoteDataSource _remote;

  @override
  Future<Either<Failure, ReportSummary>> getSummary(
      {required DateTime from, required DateTime to}) async {
    try {
      return right(await _remote.getSummary(from: from, to: to));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DecisionsReport>> getDecisions({String period = 'month'}) async {
    try {
      return right(await _remote.getDecisions(period: period));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CashFlowPoint>>> getCashFlow({DateTime? from, DateTime? to}) async {
    try {
      return right(await _remote.getCashFlow(from: from, to: to));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TopDebtor>>> getTopDebtors({int limit = 3}) async {
    try {
      return right(await _remote.getTopDebtors(limit: limit));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TrendDataPoint>>> getSeries(
      {required DateTime from, required DateTime to}) async {
    try {
      return right(await _remote.getSeries(from: from, to: to));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TopCustomer>>> getTopCustomers(
      {DateTime? from, DateTime? to}) async {
    try {
      return right(await _remote.getTopCustomers(from: from, to: to));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ExpenseByCategory>>> getExpensesByCategory(
      {required DateTime from, required DateTime to}) async {
    try {
      return right(await _remote.getExpensesByCategory(from: from, to: to));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging() async {
    try {
      return right(await _remote.getReceivablesAging());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CashFlowForecast>> getCashFlowForecast(
      {int days = 90}) async {
    try {
      return right(await _remote.getCashFlowForecast(days: days));
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, MonthlyPosition>> getMonthlyPosition() async {
    try {
      return right(await _remote.getMonthlyPosition());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, FiscalSettings>> getFiscalSettings() =>
      _guard(() => _remote.getFiscalSettings());

  @override
  Future<Either<Failure, FiscalSettings>> updateFiscalSettings(
          FiscalSettings settings) =>
      _guard(() => _remote.updateFiscalSettings(settings));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
