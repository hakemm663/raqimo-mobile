import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/customers/domain/entities/customer.dart';
import 'package:raqimo/features/customers/domain/entities/customer_statement.dart';
import 'package:raqimo/features/customers/domain/repositories/customer_repository.dart';
import 'package:raqimo/features/customers/domain/usecases/get_customers.dart';
import 'package:raqimo/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:raqimo/features/customers/presentation/cubit/customers_state.dart';

class FakeCustomerRepository implements CustomerRepository {
  Either<Failure, List<Customer>>? _listResult;
  void stubList(Either<Failure, List<Customer>> r) => _listResult = r;

  @override
  Future<Either<Failure, List<Customer>>> getCustomers({String? search}) async =>
      _listResult ?? right(const <Customer>[]);

  @override
  Future<Either<Failure, Customer>> getCustomer(String id) => throw UnimplementedError();
  @override
  Future<Either<Failure, CustomerStatement>> getCustomerStatement(String id) => throw UnimplementedError();
  @override
  Future<Either<Failure, Customer>> createCustomer(
          {required String name,
          String? nameAr,
          String? phone,
          String? email,
          String? company,
          String? address,
          String? taxNumber,
          String? currency,
          String? notes}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, Customer>> updateCustomer(
          {required String id,
          String? name,
          String? nameAr,
          String? phone,
          String? email,
          String? company,
          String? address,
          String? taxNumber,
          String? currency,
          String? notes}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, Unit>> deleteCustomer(String id) => throw UnimplementedError();
}

Customer sampleCustomer(String id) => Customer(
      id: id,
      name: 'Customer $id',
      currency: 'EGP',
      totalInvoiced: 0,
      outstanding: 0,
      overdueInvoices: 0,
    );

void main() {
  late FakeCustomerRepository repo;
  late CustomersCubit cubit;

  setUp(() {
    repo = FakeCustomerRepository();
    cubit = CustomersCubit(GetCustomers(repo));
  });

  tearDown(() => cubit.close());

  test('emits Loaded when customers returned', () async {
    repo.stubList(right(<Customer>[sampleCustomer('1')]));
    await cubit.load();
    expect(cubit.state, isA<CustomersLoaded>());
  });

  test('emits Empty when list is empty', () async {
    repo.stubList(right(const <Customer>[]));
    await cubit.load();
    expect(cubit.state, isA<CustomersEmpty>());
  });

  test('emits Offline on NetworkFailure', () async {
    repo.stubList(left(const NetworkFailure()));
    await cubit.load();
    expect(cubit.state, isA<CustomersOffline>());
  });

  test('emits Error on ServerFailure', () async {
    repo.stubList(left(const ServerFailure(userMessage: 'denied')));
    await cubit.load();
    expect(cubit.state, isA<CustomersError>());
  });
}
