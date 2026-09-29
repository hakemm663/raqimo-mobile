import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/home_summary.dart';

/// Contract the data layer must fulfil. The domain layer knows nothing about
/// Supabase, Postgres, or HTTP — only this interface.
abstract interface class HomeRepository {
  /// The combined home KPIs (amounts + change %s + currency) from the backend
  /// home-dashboard report — the single source of truth.
  Future<Either<Failure, HomeSummary>> getSummary();
}
