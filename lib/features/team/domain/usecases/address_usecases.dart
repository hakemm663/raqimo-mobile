import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/address_result.dart';
import '../repositories/address_repository.dart';

class SearchAddress implements UseCase<List<AddressResult>, String> {
  const SearchAddress(this._r);
  final AddressRepository _r;
  @override
  Future<Either<Failure, List<AddressResult>>> call(String query) => _r.search(query);
}
