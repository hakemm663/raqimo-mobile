import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/customer.dart';
import '../entities/customer_statement.dart';

abstract interface class CustomerRepository {
  Future<Either<Failure, List<Customer>>> getCustomers({String? search});
  Future<Either<Failure, Customer>> getCustomer(String id);
  Future<Either<Failure, CustomerStatement>> getCustomerStatement(String id);

  Future<Either<Failure, Customer>> createCustomer({
    required String name,
    String? nameAr,
    String? phone,
    String? email,
    String? company,
    String? address,
    String? taxNumber,
    String? currency,
    String? notes,
  });

  Future<Either<Failure, Customer>> updateCustomer({
    required String id,
    String? name,
    String? nameAr,
    String? phone,
    String? email,
    String? company,
    String? address,
    String? taxNumber,
    String? currency,
    String? notes,
  });

  Future<Either<Failure, Unit>> deleteCustomer(String id);
}
