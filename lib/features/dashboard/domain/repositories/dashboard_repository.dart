import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/dashboard_summary.dart';

/// Contract the data layer must fulfil. The domain layer knows nothing
/// about Supabase, Postgres, or HTTP — only this interface.
abstract interface class DashboardRepository {
  Future<Either<Failure, DashboardSummary>> getSummary({
    required DateTime periodStart,
    required DateTime periodEnd,
  });
}
