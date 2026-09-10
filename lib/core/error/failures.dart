/// Sealed failure types returned by the domain layer via `Either<Failure, T>`
/// (fpdart). UI never sees raw exceptions — cubits map these to copy.
sealed class Failure {
  final String? debugMessage;
  const Failure({this.debugMessage});
}

final class ServerFailure extends Failure {
  const ServerFailure({super.debugMessage});
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.debugMessage});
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
