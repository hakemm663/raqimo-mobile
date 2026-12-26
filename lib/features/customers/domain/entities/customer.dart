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

  /// Balances computed by the backend (issued invoices only; drafts and voids
  /// excluded), in the business currency.
  final double totalInvoiced;
  final double outstanding;
  final int overdueInvoices;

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
    this.totalInvoiced = 0,
    this.outstanding = 0,
    this.overdueInvoices = 0,
  });

  /// The Arabic name in an Arabic app, when there is one.
  String nameFor(String language) => language == 'ar' ? displayName : name;

  /// Arabic name when one is set, otherwise the main name.
  String get displayName => (nameAr?.isNotEmpty ?? false) ? nameAr! : name;
}
