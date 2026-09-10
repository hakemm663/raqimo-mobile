import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class GetCustomers implements UseCase<List<Customer>, NoParams> {
  final CustomerRepository _repository;
  const GetCustomers(this._repository);

  @override
  Future<Either<Failure, List<Customer>>> call(NoParams params) => _repository.getCustomers();
}
