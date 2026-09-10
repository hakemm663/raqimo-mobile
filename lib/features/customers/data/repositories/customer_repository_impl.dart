import 'package:fpdart/fpdart.dart';
import 'package:postgrest/postgrest.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_remote_data_source.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource _remote;
  const CustomerRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<Customer>>> getCustomers() async {
    try {
      return right(await _remote.getCustomers());
    } on PostgrestException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> createCustomer({
    required String name,
    String? phone,
    String? email,
  }) async {
    try {
      return right(await _remote.createCustomer(name: name, phone: phone, email: email));
    } on PostgrestException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
