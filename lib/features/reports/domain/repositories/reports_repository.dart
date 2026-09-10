import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';

abstract interface class ReportsRepository {
  Future<Either<Failure, ReportSummary>> getSummary({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, List<TrendDataPoint>>> getSeries({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, List<TopCustomer>>> getTopCustomers({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, List<ExpenseByCategory>>> getExpensesByCategory({
    required DateTime from,
    required DateTime to,
  });

  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging();
}
