import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class GetCustomers implements UseCase<List<Customer>, GetCustomersParams> {
  const GetCustomers(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, List<Customer>>> call(GetCustomersParams params) =>
      _repository.getCustomers(search: params.search);
}

class GetCustomersParams {
  const GetCustomersParams({this.search});
  final String? search;
}
