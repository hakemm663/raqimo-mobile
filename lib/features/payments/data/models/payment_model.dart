import '../../domain/entities/payment.dart';

class PaymentModel extends Payment {
  const PaymentModel({
    required super.id,
    super.invoiceId,
    required super.amount,
    required super.currency,
    super.method,
    super.reference,
    required super.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
        id: json['id'] as String,
        invoiceId: json['invoice_id'] as String?,
        amount: (json['amount'] as num? ?? 0).toDouble(),
        currency: json['currency'] as String? ?? 'EGP',
        method: json['method'] as String?,
        reference: json['reference'] as String?,
        paidAt: DateTime.parse(
            json['paid_at'] as String? ?? DateTime.now().toIso8601String()),
      );
}
