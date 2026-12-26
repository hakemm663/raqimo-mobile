/// A plan as the server sells it: its price, limits and what it includes.
class Plan {
  const Plan({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.priceEgp,
    this.featuresEn = const <String>[],
    this.featuresAr = const <String>[],
    this.cardPayments = false,
  });

  /// starter | pro | business
  final String id;
  final String nameEn;
  final String nameAr;
  final double priceEgp;
  final List<String> featuresEn;
  final List<String> featuresAr;

  /// Whether the server can take a card payment now.
  final bool cardPayments;

  String name(String lang) => lang == 'ar' && nameAr.isNotEmpty ? nameAr : nameEn;
  List<String> features(String lang) => lang == 'ar' && featuresAr.isNotEmpty ? featuresAr : featuresEn;
}
