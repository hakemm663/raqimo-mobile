/// What the backend could read from a receipt photo. Every field may be null —
/// the owner reviews and completes the form before anything is saved.
class ReceiptDraft {
  const ReceiptDraft({this.amount, this.spentAt, this.category, this.description, this.isReceipt = true});
  final double? amount;
  final DateTime? spentAt;
  final String? category;
  final String? description;

  /// False when the photo doesn't look like a receipt at all.
  final bool isReceipt;
}
