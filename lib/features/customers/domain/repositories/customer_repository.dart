import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/customer.dart';

abstract interface class CustomerRepository {
  Future<Either<Failure, List<Customer>>> getCustomers();

  Future<Either<Failure, Customer>> createCustomer({
    required String name,
    String? phone,
    String? email,
  });
}
