import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.description,
    required super.amount,
    required super.currencyCode,
    required super.date,
    super.category,
    super.notes,
    required super.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] as String,
        description: json['description'] as String,
        amount: (json['amount'] as num).toDouble(),
        currencyCode: (json['currency_code'] as String?) ?? 'EGP',
        date: DateTime.parse(json['date'] as String),
        category: json['category'] as String?,
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
