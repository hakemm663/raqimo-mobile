import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/customers/data/models/customer_model.dart';
import 'package:raqimo/features/customers/domain/entities/customer.dart';
import 'package:raqimo/features/customers/domain/find_customers.dart';
import 'package:raqimo/features/customers/domain/repositories/customer_repository.dart';
import 'package:raqimo/features/customers/domain/usecases/save_customer.dart';

class _Customers implements CustomerRepository {
  final List<(String, Map<Symbol, Object?>)> calls = <(String, Map<Symbol, Object?>)>[];

  @override
  dynamic noSuchMethod(Invocation i) {
    calls.add((i.memberName == #createCustomer ? 'create' : 'update', i.namedArguments));
    return Future<Either<Failure, Customer>>.value(right(const Customer(id: '1', name: 'Nour')));
  }
}

void main() {
  test('editing changes the customer instead of adding a second one', () async {
    final _Customers repo = _Customers();
    await SaveCustomer(repo)(const CustomerDraft(name: 'Nour', phone: ''), id: '1');
    final (String call, Map<Symbol, Object?> sent) = repo.calls.single;
    expect(call, 'update');
    expect(sent[#id], '1');
    expect(sent[#phone], '', reason: 'an emptied field has to reach the server');
  });

  test('a new customer sends only what was filled in', () async {
    final _Customers repo = _Customers();
    await SaveCustomer(repo)(const CustomerDraft(name: 'Nour'));
    expect(repo.calls.single.$1, 'create');
    expect(repo.calls.single.$2[#email], isNull);
  });

  test('a form is ready with a name and no broken email', () {
    expect(const CustomerDraft(name: '').isReady, isFalse);
    expect(const CustomerDraft(name: 'A', email: 'a@b').isReady, isFalse);
    expect(const CustomerDraft(name: 'A', email: 'a@b.co').isReady, isTrue);
  });

  test('a field emptied on the server counts as missing', () {
    expect(CustomerModel.fromJson(const <String, dynamic>{'id': '1', 'name': 'A', 'phone': ' '}).phone, isNull);
  });

  test('search finds names in both languages, and phones without their spaces', () {
    const List<Customer> all = <Customer>[
      Customer(id: '1', name: 'Nour', nameAr: 'نور', phone: '+20 100 000 0001'),
      Customer(id: '2', name: 'Delta Trading', email: 'hi@delta.example'),
    ];
    String ids(String q) => findCustomers(all, q).map((Customer c) => c.id).join();
    expect(ids(''), '12');
    expect(ids('نور'), '1');
    expect(ids('100 000'), '1');
    expect(ids('DELTA'), '2');
    expect(ids('zz'), '');
  });
}
