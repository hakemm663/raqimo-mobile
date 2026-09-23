import 'package:equatable/equatable.dart';

/// A business the signed-in account owns. Named [BusinessSummary] because the
/// list endpoint returns a trimmed shape (id/name/currency) rather than the
/// full business profile.
class BusinessSummary extends Equatable {
  const BusinessSummary({
    required this.id,
    required this.name,
    this.currencyCode = 'EGP',
  });

  final String id;
  final String name;
  final String currencyCode;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) => BusinessSummary(
        id: json['id'] as String,
        name: json['name'] as String,
        currencyCode: (json['currency_code'] as String?) ??
            (json['defaultCurrency'] as String?) ??
            'EGP',
      );

  @override
  List<Object?> get props => <Object?>[id];
}
