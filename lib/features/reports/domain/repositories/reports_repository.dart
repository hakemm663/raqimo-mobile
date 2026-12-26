import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/decisions_report.dart';
import '../entities/fiscal_settings.dart';
import '../entities/report_summary.dart';

abstract interface class ReportsRepository {
  Future<Either<Failure, ReportSummary>> getSummary({
    required DateTime from,
    required DateTime to,
  });

  /// "What to do next" for the period. [period]: month | 30d | quarter | ytd | all.
  Future<Either<Failure, DecisionsReport>> getDecisions({String period});

  /// Money in vs money out per month. Null range => backend default (YTD).
  Future<Either<Failure, List<CashFlowPoint>>> getCashFlow({
    DateTime? from,
    DateTime? to,
  });

  /// Customers who owe the most, worst-first.
  Future<Either<Failure, List<TopDebtor>>> getTopDebtors({int limit});

  Future<Either<Failure, List<TrendDataPoint>>> getSeries({
    required DateTime from,
    required DateTime to,
  });

  /// Null period => the backend default window (top customers = 90 days).
  Future<Either<Failure, List<TopCustomer>>> getTopCustomers({
    DateTime? from,
    DateTime? to,
  });

  Future<Either<Failure, List<ExpenseByCategory>>> getExpensesByCategory({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging();

  Future<Either<Failure, CashFlowForecast>> getCashFlowForecast({int days});

  Future<Either<Failure, MonthlyPosition>> getMonthlyPosition();

  Future<Either<Failure, FiscalSettings>> getFiscalSettings();

  Future<Either<Failure, FiscalSettings>> updateFiscalSettings(
      FiscalSettings settings);
}
