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
    this.isPayroll = false,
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

  /// The month's salaries in one line. Changed from Salaries, never here.
  final bool isPayroll;
}

/// The same names the web offers, so reports add up in one place.
const List<String> kExpenseCategories = <String>[
  'Rent',
  'Salaries',
  'Utilities',
  'Supplies',
  'Software',
  'Marketing',
  'Transport',
  'Maintenance',
  'Other',
];
