import '../../../../core/utils/xlsx.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';
import '../../domain/statement_table.dart';
import '../widgets/accounts_text.dart';

/// The same sheets as the website: names, order, columns and totals. An
/// accountant with both files must find the same thing in the same place.
class AccountsSheets {
  AccountsSheets(this.l) : _rtl = l.localeName == 'ar';
  final AppLocalizations l;
  final bool _rtl;

  static XlsxColumn _col(String header, double width, [CellType type = CellType.text]) =>
      (header: header, type: type, width: width);

  List<XlsxSheet> forAccountant(AccountantData d) => <XlsxSheet>[
        overview(d.statements),
        for (final ReportId id in ReportId.values) report(id, d.statements),
        vat(d.statements),
        journal(d.entries, d.accounts),
        closing(d.books),
      ];

  XlsxSheet overview(Statements s) => XlsxSheet(
        name: l.accTabNow,
        rtl: _rtl,
        columns: <XlsxColumn>[_col(spanText(s.span), 42), _col(l.accAmount, 18, CellType.money)],
        strong: const <int>{3},
        rows: <List<Object?>>[
          <Object?>[l.accRowIncome, s.income.sum.amount],
          <Object?>[l.accRowGoods, s.goods.sum.amount],
          <Object?>[l.accRowExpenses, s.expenses.sum.amount],
          <Object?>[s.net.amount < 0 ? l.accLossNow : l.accProfitNow, s.net.amount],
          <Object?>[l.accMoney, s.cashEnd],
          <Object?>[l.accCustomers, s.customersOwe],
          <Object?>[l.accSuppliers, s.suppliers],
          <Object?>[s.vatToPay < 0 ? l.accVatBack : l.accVatPay, s.vatToPay.abs()],
        ],
      );

  XlsxSheet report(ReportId id, Statements s) {
    final ReportTable t = tableOf(id, s);
    final List<String> columns = reportColumns(l, id);
    return XlsxSheet(
      name: reportName(l, id),
      rtl: _rtl,
      columns: <XlsxColumn>[
        _col(l.accAccount, 10),
        _col(spanText(s.span), 42),
        for (final String c in columns) _col(c, 18, CellType.money),
      ],
      strong: <int>{
        for (int i = 0; i < t.rows.length; i++)
          if (t.rows[i].kind != RowKind.line) i
      },
      rows: <List<Object?>>[
        for (final ReportRow r in t.rows)
          <Object?>[
            r.code,
            rowName(l, r),
            for (int i = 0; i < columns.length; i++) i < r.values.length ? r.values[i] : null,
          ],
      ],
    );
  }

  XlsxSheet vat(Statements s) => XlsxSheet(
        name: l.accVat,
        rtl: _rtl,
        columns: <XlsxColumn>[_col(spanText(s.span), 42), _col(l.accAmount, 18, CellType.money)],
        strong: const <int>{2},
        rows: <List<Object?>>[
          <Object?>[l.accVatSales, s.vatOnSales],
          <Object?>[l.accVatBuys, s.vatOnPurchases],
          <Object?>[s.vatToPay < 0 ? l.accVatBack : l.accVatPay, s.vatToPay.abs()],
        ],
      );

  /// Every line, oldest first, with its totals.
  XlsxSheet journal(List<Entry> entries, List<Account> accounts) {
    final Map<String, String> names = <String, String>{
      for (final Account a in accounts) a.code: a.name.of(l.localeName),
    };
    final List<Entry> sorted = <Entry>[...entries]..sort((Entry a, Entry b) => a.number.compareTo(b.number));
    double? some(double v) => v == 0 ? null : v;
    double sum(double Function(EntryLine) of) => roundMoney(sorted.fold<double>(
        0, (double a, Entry e) => a + e.lines.fold<double>(0, (double b, EntryLine x) => b + of(x))));
    final List<List<Object?>> rows = <List<Object?>>[
      for (final Entry e in sorted)
        for (final EntryLine x in e.lines)
          <Object?>[
            e.number,
            e.day,
            entryType(l, e),
            e.memo,
            x.code,
            names[x.code],
            some(x.debit),
            some(x.credit),
            e.by ?? 'Raqimo',
          ],
    ];
    return XlsxSheet(
      name: l.accTabJournal,
      rtl: _rtl,
      strong: <int>{rows.length},
      rows: <List<Object?>>[
        ...rows,
        <Object?>[
          null, null, null, l.accRowTotal, null, null, //
          sum((EntryLine x) => x.debit), sum((EntryLine x) => x.credit), null,
        ],
      ],
      columns: <XlsxColumn>[
        _col(l.accNo, 10, CellType.number),
        _col(l.accDate, 13, CellType.date),
        _col(l.accType, 16),
        _col(l.accWords, 40),
        _col(l.accAccountNo, 13),
        _col(l.accAccount, 30),
        _col(l.accDebit, 16, CellType.money),
        _col(l.accCredit, 16, CellType.money),
        _col(l.accBy, 18),
      ],
    );
  }

  XlsxSheet closing(Books books) => XlsxSheet(
        name: l.accTabClose,
        rtl: _rtl,
        columns: <XlsxColumn>[
          _col(l.accMonthOne, 24),
          _col(l.accFrom, 13, CellType.date),
          _col(l.accTo, 13, CellType.date),
          _col(l.accState, 26),
        ],
        rows: <List<Object?>>[
          for (final BookMonth m in books.months)
            <Object?>[spanText(m.span), m.span.from, m.span.to, monthStateText(l, m.state)],
        ],
      );
}
