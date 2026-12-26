import '../../../../core/error/failures.dart';
import '../../domain/usecases/receipts.dart';

/// What came out of reading the photo.
enum ReceiptReading { none, busy, read, notReceipt, unreadable }

class CreateExpenseState {
  const CreateExpenseState({
    this.description = '',
    this.amount = 0,
    this.spentAt,
    this.category,
    this.receipt,
    this.reading = ReceiptReading.none,
    this.saving = false,
    this.failure,
    this.savedWithReceipt,
  });

  final String description;
  final double amount;
  final DateTime? spentAt;
  final String? category;

  /// Attached once the expense is saved.
  final ReceiptFile? receipt;
  final ReceiptReading reading;
  final bool saving;
  final Failure? failure;

  /// Null until the expense is saved; false when its receipt did not upload.
  final bool? savedWithReceipt;

  bool get canSubmit =>
      description.trim().isNotEmpty &&
      amount > 0 &&
      !saving &&
      savedWithReceipt == null &&
      reading != ReceiptReading.busy;

  /// [failure] lasts until the next change.
  CreateExpenseState copyWith({
    String? description,
    double? amount,
    DateTime? spentAt,
    String? category,
    ReceiptFile? receipt,
    bool clearReceipt = false,
    ReceiptReading? reading,
    bool? saving,
    Failure? failure,
    bool? savedWithReceipt,
  }) =>
      CreateExpenseState(
        description: description ?? this.description,
        amount: amount ?? this.amount,
        spentAt: spentAt ?? this.spentAt,
        category: category ?? this.category,
        receipt: clearReceipt ? null : receipt ?? this.receipt,
        reading: reading ?? this.reading,
        saving: saving ?? this.saving,
        failure: failure,
        savedWithReceipt: savedWithReceipt ?? this.savedWithReceipt,
      );
}
