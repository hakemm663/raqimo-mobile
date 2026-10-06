import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/receipts.dart';

class CreateExpenseState {
  const CreateExpenseState({
    this.description = '',
    this.amount = 0.0,
    this.spentAt,
    this.category,
    this.receipt,
    this.scanning = false,
    this.scanNotice,
    this.receiptWarning,
    this.submission = const FormIdle(),
  });

  final String description;
  final double amount;
  final DateTime? spentAt;
  final String? category;

  /// A photo/PDF picked by the owner, attached after the expense is saved.
  final ReceiptFile? receipt;
  final bool scanning;

  /// Plain-language result of the last scan (what was filled in, or why not).
  final String? scanNotice;

  /// Set when the expense saved but the receipt didn't upload.
  final String? receiptWarning;
  final FormSubmissionState submission;

  bool get canSubmit => description.trim().isNotEmpty && amount > 0 && submission is! FormSubmitting && !scanning;

  CreateExpenseState copyWith({
    String? description,
    double? amount,
    DateTime? spentAt,
    String? category,
    ReceiptFile? receipt,
    bool clearReceipt = false,
    bool? scanning,
    String? scanNotice,
    bool clearScanNotice = false,
    String? receiptWarning,
    FormSubmissionState? submission,
  }) =>
      CreateExpenseState(
        description: description ?? this.description,
        amount: amount ?? this.amount,
        spentAt: spentAt ?? this.spentAt,
        category: category ?? this.category,
        receipt: clearReceipt ? null : (receipt ?? this.receipt),
        scanning: scanning ?? this.scanning,
        scanNotice: clearScanNotice ? null : (scanNotice ?? this.scanNotice),
        receiptWarning: receiptWarning ?? this.receiptWarning,
        submission: submission ?? this.submission,
      );
}
