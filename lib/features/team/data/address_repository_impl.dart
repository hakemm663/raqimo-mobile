import 'package:fpdart/fpdart.dart';
import '../../../core/error/failures.dart';
import '../domain/entities/address_result.dart';
import '../domain/repositories/address_repository.dart';
import 'address_search_data_source.dart';

class AddressRepositoryImpl implements AddressRepository {
  const AddressRepositoryImpl(this._remote);
  final AddressSearchDataSource _remote;

  @override
  Future<Either<Failure, List<AddressResult>>> search(String query) async {
    try {
      return right(await _remote.search(query));
    } catch (e) {
      return left(const NetworkFailure());
    }
  }
}
