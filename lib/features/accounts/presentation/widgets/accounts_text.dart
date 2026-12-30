import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/statement_table.dart';

/// "December 2026", "Oct – Dec 2026", "2026" or two days.
String spanText(Span s) {
  final DateTime from = s.from;
  final DateTime to = s.to;
  final bool whole = from.day == 1 && to.add(const Duration(days: 1)).day == 1;
  if (!whole) return from == to ? formatDate(from) : '${formatDate(from)} – ${formatDate(to)}';
  if (from.year == to.year) {
    if (from.month == to.month) return formatMonth(from);
    if (from.month == 1 && to.month == 12) return '${from.year}';
    return '${formatMonthAbbr(from)} – ${formatMonthAbbr(to)} ${to.year}';
  }
  return '${formatMonthAbbr(from)} ${from.year} – ${formatMonthAbbr(to)} ${to.year}';
}

String reportName(AppLocalizations l, ReportId id) => switch (id) {
      ReportId.profit => l.accProfitLoss,
      ReportId.balance => l.accBalance,
      ReportId.cash => l.accCash,
      ReportId.trial => l.accTrial,
    };

List<String> reportColumns(AppLocalizations l, ReportId id) => switch (id) {
      ReportId.profit || ReportId.balance => <String>[l.accThis, l.accBefore],
      ReportId.cash => <String>[l.accAmount],
      ReportId.trial => <String>[l.accStart, l.accDebit, l.accCredit, l.accEnd],
    };

String rowName(AppLocalizations l, ReportRow r) {
  if (r.name != null) return r.name!.of(l.localeName);
  if (r.bucket != null) return _bucket(l, r.bucket!);
  return switch (r.word!) {
    RowWord.income => l.accRowIncome,
    RowWord.totalIncome => l.accRowTotalIncome,
    RowWord.goods => l.accRowGoods,
    RowWord.totalGoods => l.accRowTotalGoods,
    RowWord.gross => l.accRowGross,
    RowWord.expenses => l.accRowExpenses,
    RowWord.totalExpenses => l.accRowTotalExpenses,
    RowWord.profit => l.accRowProfit,
    RowWord.loss => l.accRowLoss,
    RowWord.has => l.accRowHas,
    RowWord.totalHas || RowWord.total => l.accRowTotal,
    RowWord.owes => l.accRowOwes,
    RowWord.totalOwed => l.accRowTotalOwed,
    RowWord.share => l.accRowShare,
    RowWord.totalShare => l.accRowTotalShare,
    RowWord.openProfit => l.accRowOpenProfit,
    RowWord.owedAndShare => l.accRowOwedShare,
    RowWord.cashStart => l.accRowCashStart,
    RowWord.cashEnd => l.accRowCashEnd,
  };
}

String _bucket(AppLocalizations l, String bucket) => switch (bucket) {
      'opening' => l.accCashOpening,
      'customers' => l.accCashCustomers,
      'refunds' => l.accCashRefunds,
      'salaries' => l.accCashSalaries,
      'suppliers' => l.accCashSuppliers,
      'taxes' => l.accCashTaxes,
      'investing' => l.accCashInvesting,
      'financing' => l.accCashFinancing,
      _ => l.accCashExpenses,
    };

String entryType(AppLocalizations l, Entry e) => e.isReversal
    ? l.accReversal
    : switch (e.source) {
        'invoice' => l.accFromInvoice,
        'payment' => l.accFromPayment,
        'return' => l.accFromReturn,
        'expense' => l.accFromExpense,
        'expense_paid' => l.accFromExpensePaid,
        'stock' => l.accFromStock,
        'order' => l.accFromOrder,
        'stock_open' => l.accFromStockOpen,
        'opening' => l.accFromOpening,
        'manual' => l.accFromManual,
        'spread' => l.accFromSpread,
        'year' => l.accFromYear,
        _ => e.source,
      };

String monthStateText(AppLocalizations l, MonthState s) => switch (s) {
      MonthState.locked => l.accStLocked,
      MonthState.closed => l.accStClosed,
      MonthState.ready => l.accStReady,
      MonthState.waiting => l.accStWaiting,
      MonthState.now => l.accStNow,
    };
