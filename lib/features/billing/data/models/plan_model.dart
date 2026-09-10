import '../../domain/entities/plan.dart';

class PlanModel extends Plan {
  const PlanModel({
    required super.id,
    required super.nameEn,
    required super.nameAr,
    required super.priceEgp,
    super.invoiceLimit,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
        id: json['id'] as String,
        nameEn: json['nameEn'] as String? ?? json['name_en'] as String? ?? '',
        nameAr: json['nameAr'] as String? ?? json['name_ar'] as String? ?? '',
        priceEgp: (json['priceEgp'] as num? ??
                json['price_egp'] as num? ??
                0)
            .toDouble(),
        invoiceLimit: (json['invoiceLimit'] as num? ??
                json['invoice_limit'] as num?)
            ?.toInt(),
      );
}
