class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.currency,
    required this.spentAt,
    this.category,
    this.receiptUrl,
    this.hasReceipt = false,
  });

  final String id;
  final String description;
  final double amount;
  final String currency;
  final DateTime spentAt;
  final String? category;
  final String? receiptUrl;

  /// A receipt file is stored privately for this expense.
  final bool hasReceipt;
}

const List<String> kExpenseCategories = [
  'Office & Supplies',
  'Salaries & Payroll',
  'Marketing & Ads',
  'Software & Subscriptions',
  'Travel & Transportation',
  'Utilities & Bills',
  'Equipment',
  'Rent',
  'Legal & Professional',
  'Other',
];
