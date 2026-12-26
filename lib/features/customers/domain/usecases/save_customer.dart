import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

/// What the form holds. Empty fields are ''.
class CustomerDraft {
  const CustomerDraft({
    required this.name,
    this.phone = '',
    this.email = '',
    this.company = '',
    this.address = '',
    this.taxNumber = '',
  });

  final String name;
  final String phone;
  final String email;
  final String company;
  final String address;
  final String taxNumber;

  bool get emailLooksWrong => email.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email);
  bool get isReady => name.isNotEmpty && !emailLooksWrong;
}

/// Adds a customer, or changes the one with [id].
class SaveCustomer {
  const SaveCustomer(this._customers);
  final CustomerRepository _customers;

  Future<Either<Failure, Customer>> call(CustomerDraft d, {String? id}) {
    if (id != null) {
      // '' goes too: it empties a field that was filled before.
      return _customers.updateCustomer(
        id: id,
        name: d.name,
        phone: d.phone,
        email: d.email,
        company: d.company,
        address: d.address,
        taxNumber: d.taxNumber,
      );
    }
    String? filled(String s) => s.isEmpty ? null : s;
    return _customers.createCustomer(
      name: d.name,
      phone: filled(d.phone),
      email: filled(d.email),
      company: filled(d.company),
      address: filled(d.address),
      taxNumber: filled(d.taxNumber),
    );
  }
}
