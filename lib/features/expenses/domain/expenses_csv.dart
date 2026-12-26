import 'entities/expense.dart';

/// The list as a table for Excel or an accountant.
String expensesCsv(List<Expense> expenses) {
  String cell(String v) {
    // Text starting like a formula would run when the file is opened.
    final String safe = RegExp(r'^[=+\-@\t\r]').hasMatch(v) ? "'$v" : v;
    return '"${safe.replaceAll('"', '""')}"';
  }

  // The mark at the start makes Excel read Arabic correctly.
  return '\ufeff${<String>[
    'Date,Description,Category,Amount,Currency',
    for (final Expense e in expenses)
      '${e.spentAt.toIso8601String().substring(0, 10)},${cell(e.description)},${cell(e.category ?? '')},${e.amount.toStringAsFixed(2)},${e.currency}',
  ].join('\r\n')}';
}
