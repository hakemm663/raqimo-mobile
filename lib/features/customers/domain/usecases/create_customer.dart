import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

class CreateCustomerParams {
  const CreateCustomerParams({
    required this.name,
    this.nameAr,
    this.phone,
    this.email,
    this.company,
    this.address,
    this.taxNumber,
    this.currency,
    this.notes,
  });

  final String name;
  final String? nameAr;
  final String? phone;
  final String? email;
  final String? company;
  final String? address;
  final String? taxNumber;
  final String? currency;
  final String? notes;
}

class CreateCustomer implements UseCase<Customer, CreateCustomerParams> {
  const CreateCustomer(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, Customer>> call(CreateCustomerParams params) =>
      _repository.createCustomer(
        name: params.name,
        nameAr: params.nameAr,
        phone: params.phone,
        email: params.email,
        company: params.company,
        address: params.address,
        taxNumber: params.taxNumber,
        currency: params.currency,
        notes: params.notes,
      );
}
