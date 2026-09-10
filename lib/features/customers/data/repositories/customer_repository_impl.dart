import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_statement.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_remote_data_source.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  const CustomerRepositoryImpl(this._remote);
  final CustomerRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Customer>>> getCustomers(
      {String? search}) async {
    try {
      return right(await _remote.getCustomers(search: search));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> getCustomer(String id) async {
    try {
      return right(await _remote.getCustomer(id));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerStatement>> getCustomerStatement(
      String id) async {
    try {
      return right(await _remote.getCustomerStatement(id));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      return right(await _remote.createCustomer(
        name: name,
        nameAr: nameAr,
        phone: phone,
        email: email,
        company: company,
        address: address,
        taxNumber: taxNumber,
        currency: currency,
        notes: notes,
      ));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      return right(await _remote.updateCustomer(
        id: id,
        name: name,
        nameAr: nameAr,
        phone: phone,
        email: email,
        company: company,
        address: address,
        taxNumber: taxNumber,
        currency: currency,
        notes: notes,
      ));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCustomer(String id) async {
    try {
      await _remote.deleteCustomer(id);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
