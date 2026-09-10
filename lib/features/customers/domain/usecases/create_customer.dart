import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class CreateCustomerParams {
  final String name;
  final String? phone;
  final String? email;
  const CreateCustomerParams({required this.name, this.phone, this.email});
}

class CreateCustomer implements UseCase<Customer, CreateCustomerParams> {
  final CustomerRepository _repository;
  const CreateCustomer(this._repository);

  @override
  Future<Either<Failure, Customer>> call(CreateCustomerParams params) {
    return _repository.createCustomer(name: params.name, phone: params.phone, email: params.email);
  }
}
