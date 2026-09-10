/// A subscription plan offered via Paymob. Prices are in EGP.
class Plan {
  final String id; // free | pro | business
  final String nameEn;
  final String nameAr;
  final double priceEgp;
  final int? invoiceLimit; // null = unlimited

  const Plan({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.priceEgp,
    this.invoiceLimit,
  });

  bool get isFree => priceEgp == 0;
}
