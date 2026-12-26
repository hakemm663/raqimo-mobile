import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/address_result.dart';

abstract interface class AddressRepository {
  /// Free-text place search. Only the typed text leaves the device.
  Future<Either<Failure, List<AddressResult>>> search(String query);
}
