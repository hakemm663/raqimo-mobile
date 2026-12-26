/// Sealed failure types returned by the domain layer via `Either<Failure, T>`
/// (fpdart). UI never sees raw exceptions — cubits map these to copy.
sealed class Failure {
  final String? debugMessage;
  const Failure({this.debugMessage});
}

final class ServerFailure extends Failure {
  /// A message the Raqimo API wrote for the owner (4xx business rules such as
  /// "Free plan limit reached" or "That is more than the EGP 500 still owed").
  /// Safe to show as-is; null for 5xx/unknown errors.
  final String? userMessage;

  /// Stable machine code from the API (e.g. `free_plan_limit`).
  final String? code;
  const ServerFailure({super.debugMessage, this.userMessage, this.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.debugMessage});
}

/// A business-scoped call was made before a business was active.
final class BusinessRequiredFailure extends Failure {
  const BusinessRequiredFailure({super.debugMessage});
}

final class AuthFailure extends Failure {
  const AuthFailure({super.debugMessage});
}

final class ValidationFailure extends Failure {
  final String field;
  const ValidationFailure(this.field, {super.debugMessage});
}

final class CacheFailure extends Failure {
  const CacheFailure({super.debugMessage});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.debugMessage});
}
