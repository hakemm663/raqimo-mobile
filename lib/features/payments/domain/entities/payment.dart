/// A recorded payment against an invoice (or a standalone cash-in). Payments
/// are recorded manually — the owner collects out-of-band (InstaPay, bank
/// transfer, cash) and marks it here, which drives collected/outstanding.
class Payment {
  final String id;
  final String? invoiceId;
  final double amount;
  final String currency;
  final String? method;
  final String? reference;
  final DateTime paidAt;

  const Payment({
    required this.id,
    this.invoiceId,
    required this.amount,
    required this.currency,
    this.method,
    this.reference,
    required this.paidAt,
  });
}

/// How the money arrived. Mirrors the backend `PAYMENT_METHODS`.
enum PaymentMethod {
  instapay,
  bankTransfer,
  wallet,
  cash,
  card,
  cheque,
  other;

  /// The wire value sent to the backend `method` field.
  String get wire => switch (this) {
        PaymentMethod.instapay => 'instapay',
        PaymentMethod.bankTransfer => 'bank_transfer',
        PaymentMethod.wallet => 'mobile_wallet',
        PaymentMethod.cash => 'cash',
        PaymentMethod.card => 'card',
        PaymentMethod.cheque => 'cheque',
        PaymentMethod.other => 'other',
      };

  static PaymentMethod? fromWire(String? v) => switch (v) {
        'instapay' => PaymentMethod.instapay,
        'bank_transfer' => PaymentMethod.bankTransfer,
        'mobile_wallet' || 'wallet' => PaymentMethod.wallet,
        'cash' => PaymentMethod.cash,
        'card' => PaymentMethod.card,
        'cheque' => PaymentMethod.cheque,
        'other' => PaymentMethod.other,
        _ => null,
      };

  String get label => switch (this) {
        PaymentMethod.instapay => 'InstaPay',
        PaymentMethod.bankTransfer => 'Bank transfer',
        PaymentMethod.wallet => 'Mobile wallet',
        PaymentMethod.cash => 'Cash',
        PaymentMethod.card => 'Card',
        PaymentMethod.cheque => 'Cheque',
        PaymentMethod.other => 'Other',
      };

  String get labelAr => switch (this) {
        PaymentMethod.instapay => 'إنستاباي',
        PaymentMethod.bankTransfer => 'تحويل بنكي',
        PaymentMethod.wallet => 'محفظة إلكترونية',
        PaymentMethod.cash => 'نقدًا',
        PaymentMethod.card => 'بطاقة',
        PaymentMethod.cheque => 'شيك',
        PaymentMethod.other => 'أخرى',
      };
}
