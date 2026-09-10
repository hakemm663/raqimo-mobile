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

/// The payout channels a business owner can collect through. Rendered as the
/// method options when recording a payment.
enum PaymentMethod {
  instapay,
  bankTransfer,
  wallet,
  cash,
  other;

  /// The wire value sent to the backend `method` field.
  String get wire => switch (this) {
        PaymentMethod.instapay => 'instapay',
        PaymentMethod.bankTransfer => 'bank_transfer',
        PaymentMethod.wallet => 'wallet',
        PaymentMethod.cash => 'cash',
        PaymentMethod.other => 'other',
      };

  String get label => switch (this) {
        PaymentMethod.instapay => 'InstaPay',
        PaymentMethod.bankTransfer => 'Bank transfer',
        PaymentMethod.wallet => 'Mobile wallet',
        PaymentMethod.cash => 'Cash',
        PaymentMethod.other => 'Other',
      };
}
