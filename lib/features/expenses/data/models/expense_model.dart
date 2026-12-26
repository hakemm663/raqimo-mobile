import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.description,
    required super.amount,
    required super.currency,
    required super.spentAt,
    super.category,
    super.receiptUrl,
    super.hasReceipt,
    super.isPayroll,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] as String,
        description: json['description'] as String? ?? '',
        amount: (json['amount'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'EGP',
        spentAt: DateTime.parse(
            json['spent_at'] as String? ?? DateTime.now().toIso8601String()),
        category: json['category'] as String?,
        receiptUrl: json['receipt_url'] as String?,
        hasReceipt: (json['receipt_path'] as String?)?.isNotEmpty ?? false,
        isPayroll: json['source'] == 'payroll',
      );
}
