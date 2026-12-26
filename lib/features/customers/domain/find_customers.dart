import 'entities/customer.dart';

/// Customers whose name, company, email or phone holds [query]. Spaces and
/// dashes in a phone number do not matter.
List<Customer> findCustomers(List<Customer> all, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return all;
  final String digits = q.replaceAll(RegExp(r'[\s\-()+]'), '');
  final bool isPhone = digits.length >= 3 && int.tryParse(digits) != null;
  return <Customer>[
    for (final Customer c in all)
      if (<String?>[c.name, c.nameAr, c.company, c.email].any((String? s) => s?.toLowerCase().contains(q) ?? false) ||
          (isPhone && (c.phone?.replaceAll(RegExp(r'[\s\-()+]'), '').contains(digits) ?? false)))
        c,
  ];
}
