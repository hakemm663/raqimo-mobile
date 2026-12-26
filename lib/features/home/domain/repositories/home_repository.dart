import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/home_summary.dart';

/// Contract the data layer must fulfil. The domain layer knows nothing about
/// Supabase, Postgres, or HTTP — only this interface.
abstract interface class HomeRepository {
  /// The combined home KPIs (amounts + change %s + currency) from the backend
  /// home report — the single source of truth. [period] is one of
  /// month | 30d | quarter | ytd | all; a [from]/[to] range overrides it
  /// (used for the "today" money tile).
  ///
  /// On success the answer is saved on the device (per user + business) so a
  /// later cold start can show it at once; see [cachedSummary].
  Future<Either<Failure, HomeSummary>> getSummary({String period, DateTime? from, DateTime? to});

  /// The last saved answer for these parameters, or null when there is none.
  /// A best-effort read of the on-device copy — never hits the network — so the
  /// screen can paint instantly before [getSummary] revalidates.
  Future<HomeSummary?> cachedSummary({String period, DateTime? from, DateTime? to});
}
