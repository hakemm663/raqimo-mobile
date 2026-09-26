import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/home_change.dart';

/// Contract the data layer must fulfil. The domain layer knows nothing about
/// Supabase, Postgres, or HTTP — only this interface.
abstract interface class HomeRepository {
  /// Period-over-period change %s (+ currency) from the home-dashboard report.
  Future<Either<Failure, HomeChange>> getChange();
}
