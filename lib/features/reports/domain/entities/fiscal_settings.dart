/// Business fiscal-year and budget settings — `GET/PUT /reports/fiscal-settings`.
///
/// [fiscalYearStartMonth] is 1-based (1 = January … 12 = December).
/// [monthlyBudget] is null when the owner hasn't set one.
class FiscalSettings {
  const FiscalSettings({
    required this.businessId,
    required this.fiscalYearStartMonth,
    this.monthlyBudget,
    required this.currency,
  });

  final String businessId;

  /// 1–12. Determines the annual-period start for fiscal KPIs.
  final int fiscalYearStartMonth;

  /// Optional monthly expense/revenue budget target.
  final double? monthlyBudget;

  /// The business's currency code (e.g. 'EGP').
  final String currency;

  factory FiscalSettings.fromJson(Map<String, dynamic> json) => FiscalSettings(
        businessId: json['business_id'] as String? ?? '',
        fiscalYearStartMonth:
            (json['fiscal_year_start_month'] as num?)?.toInt() ?? 1,
        monthlyBudget: json['monthly_budget'] != null
            ? (json['monthly_budget'] as num).toDouble()
            : null,
        currency: json['currency'] as String? ?? 'EGP',
      );

  Map<String, dynamic> toUpdatePayload() => <String, dynamic>{
        'fiscalYearStartMonth': fiscalYearStartMonth,
        'monthlyBudget': monthlyBudget,
        'currency': currency,
      };

  FiscalSettings copyWith({
    int? fiscalYearStartMonth,
    double? monthlyBudget,
    bool clearBudget = false,
    String? currency,
  }) =>
      FiscalSettings(
        businessId: businessId,
        fiscalYearStartMonth:
            fiscalYearStartMonth ?? this.fiscalYearStartMonth,
        monthlyBudget:
            clearBudget ? null : (monthlyBudget ?? this.monthlyBudget),
        currency: currency ?? this.currency,
      );
}
