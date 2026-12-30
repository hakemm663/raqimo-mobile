import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/consent.dart';

abstract interface class ConsentRepository {
  Future<Either<Failure, Consents>> get(String customerId);

  /// Writes down what the customer said in person, and gives the new state.
  Future<Either<Failure, Consents>> add(String customerId, ConsentChannel channel, {required bool granted});
}
