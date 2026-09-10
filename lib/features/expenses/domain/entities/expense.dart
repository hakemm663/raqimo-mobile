class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.currencyCode,
    required this.date,
    this.category,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String description;
  final double amount;
  final String currencyCode;
  final DateTime date;
  final String? category;
  final String? notes;
  final DateTime createdAt;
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
