import '../../../core/utils/bi_text.dart';

/// The days a report is about. Plain days in UTC, so no time zone can move them.
class Span {
  const Span(this.from, this.to);
  final DateTime from;
  final DateTime to;

  @override
  bool operator ==(Object other) => other is Span && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(from, to);
}

/// 2026-12-31, as the server and the names of files write a day.
String dayText(DateTime d) =>
    '${'${d.year}'.padLeft(4, '0')}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

DateTime dayOf(String text) {
  final DateTime d = DateTime.parse(text);
  return DateTime.utc(d.year, d.month, d.day);
}

/// [own] is two days the person chose.
enum PeriodKind {
  month(1),
  quarter(3),
  year(12),
  own(0);

  const PeriodKind(this.months);
  final int months;
}

/// The month, quarter or year [day] is in. Quarters and years follow the month
/// in which the business starts its year.
Span periodOf(PeriodKind kind, DateTime day, {int yearMonth = 1}) {
  final int back = (day.month - yearMonth) % kind.months;
  final int first = day.month - back;
  return Span(DateTime.utc(day.year, first), DateTime.utc(day.year, first + kind.months, 0));
}

/// The books of the business: are they on, and what is closed.
class Books {
  const Books({
    required this.on,
    this.start,
    this.today,
    this.currency = 'EGP',
    this.closedThrough,
    this.lockedThrough,
    this.problems = 0,
    this.yearMonth = 1,
  });
  final bool on;
  final DateTime? start;
  final DateTime? today;
  final String currency;
  final DateTime? closedThrough;
  final DateTime? lockedThrough;

  /// Documents that are not in the accounts yet.
  final int problems;
  final int yearMonth;

  /// Every month since the first day, newest first. [MonthState.ready] is the
  /// one to close next.
  List<BookMonth> get months {
    final DateTime? first = start;
    final DateTime? now = today;
    if (first == null || now == null) return const <BookMonth>[];
    final List<BookMonth> out = <BookMonth>[];
    bool next = true;
    for (Span m = periodOf(PeriodKind.month, first);
        !m.from.isAfter(now);
        m = periodOf(PeriodKind.month, DateTime.utc(m.from.year, m.from.month + 1))) {
      final MonthState state = _done(m, lockedThrough)
          ? MonthState.locked
          : _done(m, closedThrough)
              ? MonthState.closed
              : !m.to.isBefore(now)
                  ? MonthState.now
                  : next
                      ? MonthState.ready
                      : MonthState.waiting;
      if (state == MonthState.ready) next = false;
      out.add((span: m, state: state));
    }
    return out.reversed.toList();
  }

  static bool _done(Span m, DateTime? through) => through != null && !m.to.isAfter(through);

  /// The month to close next, or null.
  Span? get monthToClose {
    for (final BookMonth m in months) {
      if (m.state == MonthState.ready) return m.span;
    }
    return null;
  }
}

enum MonthState { locked, closed, ready, waiting, now }

typedef BookMonth = ({Span span, MonthState state});

class AccountLine {
  const AccountLine(this.code, this.name, this.amount, this.before);
  final String code;
  final BiText name;
  final double amount;
  final double? before;
}

typedef Sum = ({double amount, double? before});

class Section {
  const Section(this.lines, this.sum);
  final List<AccountLine> lines;
  final Sum sum;
}

class TrialLine {
  const TrialLine(this.code, this.name, this.opening, this.debit, this.credit, this.closing);
  final String code;
  final BiText name;
  final double opening;
  final double debit;
  final double credit;
  final double closing;
}

class Statements {
  const Statements({
    required this.span,
    required this.income,
    required this.goods,
    required this.gross,
    required this.expenses,
    required this.net,
    required this.assets,
    required this.owed,
    required this.equity,
    required this.openProfit,
    required this.sheetBalanced,
    required this.cashStart,
    required this.cashMoves,
    required this.cashEnd,
    required this.cashBalanced,
    required this.vatOnSales,
    required this.vatOnPurchases,
    required this.vatToPay,
    required this.trial,
    required this.suppliers,
    required this.suppliersOld,
  });
  final Span span;
  final Section income;
  final Section goods;
  final Sum gross;
  final Section expenses;
  final Sum net;
  final Section assets;
  final Section owed;
  final Section equity;
  final Sum openProfit;
  final bool sheetBalanced;
  final double cashStart;
  final List<({String bucket, double amount})> cashMoves;
  final double cashEnd;
  final bool cashBalanced;
  final double vatOnSales;
  final double vatOnPurchases;

  /// Below zero: the tax office owes the business.
  final double vatToPay;
  final List<TrialLine> trial;

  /// Owed to suppliers, and the part older than 90 days.
  final double suppliers;
  final double suppliersOld;

  static const String customersCode = '1100';
  static const String suppliersCode = '2010';
  static const String vatSalesCode = '2100';
  static const String vatPurchasesCode = '1400';
  static final RegExp _money = RegExp(r'^10[1-5]0$');

  bool get balanced => sheetBalanced && cashBalanced;
  bool get empty => income.sum.amount == 0 && goods.sum.amount == 0 && expenses.sum.amount == 0;
  double get customersOwe => amountOf(customersCode);
  double amountOf(String code) =>
      assets.lines.where((AccountLine x) => x.code == code).fold(0, (double a, AccountLine x) => a + x.amount);

  /// Cash, bank, wallets and cards.
  List<AccountLine> get money => <AccountLine>[
        for (final AccountLine x in assets.lines)
          if (_money.hasMatch(x.code)) x
      ];

  /// How much better (above zero) than the period before; null when unknown.
  double? get change => switch (net.before) { null || 0 => null, final double b => roundMoney(net.amount - b) };
}

double roundMoney(double v) => (v * 100).roundToDouble() / 100;

class EntryLine {
  const EntryLine(this.code, this.debit, this.credit);
  final String code;
  final double debit;
  final double credit;
}

/// One entry of the journal.
class Entry {
  const Entry({
    required this.id,
    required this.number,
    required this.day,
    required this.docDay,
    required this.source,
    required this.sourceId,
    required this.isReversal,
    required this.memo,
    required this.by,
    required this.lines,
  });
  final String id;
  final int number;
  final DateTime day;

  /// The day of the document itself: a closed month moves [day], never this.
  final DateTime docDay;

  /// invoice, payment, return, expense, expense_paid, stock, order, manual …
  final String source;
  final String? sourceId;
  final bool isReversal;
  final String memo;

  /// Null when Raqimo wrote it by itself.
  final String? by;
  final List<EntryLine> lines;
  double get amount => lines.fold(0, (double a, EntryLine x) => a + x.debit);
}

class LedgerRow {
  const LedgerRow({
    required this.entryId,
    required this.number,
    required this.day,
    required this.memo,
    required this.amount,
    required this.balance,
  });
  final String entryId;
  final int number;
  final DateTime day;
  final String memo;

  /// Above zero: the account grew, whichever side that is for this account.
  final double amount;
  final double balance;
}

class Account {
  const Account(this.code, this.name);
  final String code;
  final BiText name;
}

typedef Page<T> = ({List<T> rows, int total});

/// What to look at before a month is closed.
class Checks {
  const Checks({
    required this.balanced,
    required this.problems,
    required this.customersMatch,
    required this.stockMatch,
    required this.cash,
    required this.bank,
    required this.wallets,
    required this.cards,
    required this.billsUnpaid,
    required this.vatToPay,
    required this.productsWithoutCost,
    required this.otherCurrency,
    required this.openingGiven,
  });
  final bool balanced;
  final int problems;
  final bool customersMatch;
  final bool stockMatch;
  final double cash;
  final double bank;
  final double wallets;
  final double cards;
  final double billsUnpaid;
  final double vatToPay;
  final int productsWithoutCost;
  final int otherCurrency;
  final bool openingGiven;

  bool get mayClose => balanced && problems == 0;
}

/// The paper an entry was written from.
sealed class SourceDocument {
  const SourceDocument();
}

class InvoiceDocument extends SourceDocument {
  const InvoiceDocument(this.id);
  final String id;
}

class OrderDocument extends SourceDocument {
  const OrderDocument(this.id);
  final String id;
}

class ExpenseDocument extends SourceDocument {
  const ExpenseDocument({
    required this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.currency,
    required this.day,
    required this.hasReceipt,
  });
  final String id;
  final String description;
  final String? category;
  final double amount;
  final String currency;
  final DateTime day;
  final bool hasReceipt;
}
