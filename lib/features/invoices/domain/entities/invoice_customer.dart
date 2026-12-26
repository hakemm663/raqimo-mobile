class InvoiceCustomer {
  final String id;
  final String? code;
  final String name;
  final String? nameAr;
  final String? phone;
  final String? email;
  final String? company;

  const InvoiceCustomer({
    required this.id,
    this.code,
    required this.name,
    this.nameAr,
    this.phone,
    this.email,
    this.company,
  });
}
