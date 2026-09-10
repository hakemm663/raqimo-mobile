import 'package:fpdart/fpdart.dart';
import '../error/failures.dart';

/// Base contract for domain use cases. Cubits depend on these, never on
/// repositories or data sources directly (see .claude/skills/flutter-cubit).
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Marker for use cases that take no parameters.
final class NoParams {
  const NoParams();
}
