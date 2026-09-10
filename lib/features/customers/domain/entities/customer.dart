class Customer {
  final String id;
  final String? code;
  final String name;
  final String? nameAr;
  final String? phone;
  final String? email;
  final String? company;
  final String? address;
  final String? taxNumber;
  final String currency;
  final String? notes;

  const Customer({
    required this.id,
    this.code,
    required this.name,
    this.nameAr,
    this.phone,
    this.email,
    this.company,
    this.address,
    this.taxNumber,
    this.currency = 'EGP',
    this.notes,
  });

  String get displayName => nameAr ?? name;
}
