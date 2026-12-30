import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/consent.dart';
import '../repositories/consent_repository.dart';

class GetConsents {
  const GetConsents(this._repo);
  final ConsentRepository _repo;
  Future<Either<Failure, Consents>> call(String customerId) => _repo.get(customerId);
}

class SaveConsent {
  const SaveConsent(this._repo);
  final ConsentRepository _repo;
  Future<Either<Failure, Consents>> call(String customerId, ConsentChannel channel, {required bool granted}) =>
      _repo.add(customerId, channel, granted: granted);
}
