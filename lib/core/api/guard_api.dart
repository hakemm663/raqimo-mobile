import 'package:fpdart/fpdart.dart';

import '../error/api_failure.dart';
import '../error/failures.dart';
import 'backend_api_client.dart';

/// Runs a call of a data source; what it throws becomes a [Failure].
Future<Either<Failure, T>> guardApi<T>(Future<T> Function() call) async {
  try {
    return right(await call());
  } on BackendApiException catch (e) {
    return left(failureFromApi(e));
  } catch (e) {
    return left(UnknownFailure(debugMessage: e.toString()));
  }
}

/// The same for a call that only does something.
Future<Either<Failure, Unit>> guardApiUnit(Future<void> Function() call) => guardApi(() async {
      await call();
      return unit;
    });
