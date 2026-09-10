import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer_statement.dart';
import '../repositories/customer_repository.dart';

class GetCustomerStatement implements UseCase<CustomerStatement, String> {
  const GetCustomerStatement(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, CustomerStatement>> call(String customerId) =>
      _repository.getCustomerStatement(customerId);
}
