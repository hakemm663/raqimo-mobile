import 'package:equatable/equatable.dart';

/// A business the signed-in account owns. Named [BusinessSummary] because the
/// list endpoint returns a trimmed shape (id/name/currency) rather than the
/// full business profile.
class BusinessSummary extends Equatable {
  const BusinessSummary({
    required this.id,
    required this.name,
    this.currencyCode = 'EGP',
    this.defaultVatRate = 0,
  });

  final String id;
  final String name;
  final String currencyCode;

  /// The business's usual VAT rate in percent (0 = no VAT). New invoices use
  /// it unless the owner turns VAT off for that invoice.
  final double defaultVatRate;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) => BusinessSummary(
        id: json['id'] as String,
        name: json['name'] as String,
        // GET /businesses returns raw rows (default_currency); older shapes
        // used currency_code/defaultCurrency.
        currencyCode: (json['default_currency'] as String?) ??
            (json['currency_code'] as String?) ??
            (json['defaultCurrency'] as String?) ??
            'EGP',
        defaultVatRate: ((json['default_vat_rate'] ?? json['defaultVatRate']) as num?)?.toDouble() ?? 0,
      );

  @override
  List<Object?> get props => <Object?>[id];
}
