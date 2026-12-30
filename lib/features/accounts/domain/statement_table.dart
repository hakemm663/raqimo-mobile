import '../../../core/utils/bi_text.dart';
import 'accounts.dart';

/// The name is also part of the name of its file, as on the website.
enum ReportId { profit, balance, cash, trial }

/// The words of a statement; the screen and the files say them in the
/// language of the app.
enum RowWord {
  income,
  totalIncome,
  goods,
  totalGoods,
  gross,
  expenses,
  totalExpenses,
  profit,
  loss,
  has,
  totalHas,
  owes,
  totalOwed,
  share,
  totalShare,
  openProfit,
  owedAndShare,
  cashStart,
  cashEnd,
  total,
}

enum RowKind { head, line, sum, result }

class ReportRow {
  const ReportRow(this.kind, this.values, {this.word, this.name, this.bucket, this.code, this.isCost = false});
  final RowKind kind;

  /// This period and the one before; for the trial balance: start, debit,
  /// credit and end. Null: unknown, shown as nothing.
  final List<double?> values;
  final RowWord? word;
  final BiText? name;
  final String? bucket;

  /// The account behind the number.
  final String? code;

  /// Money that went out: red and with a minus on the screen.
  final bool isCost;
}

class ReportTable {
  const ReportTable(this.id, this.rows, {this.warn = false});
  final ReportId id;
  final List<ReportRow> rows;

  /// It does not add up: nobody should use it yet.
  final bool warn;
}

/// The same rows on the screen, in Excel and on paper.
ReportTable tableOf(ReportId id, Statements s) => switch (id) {
      ReportId.profit => ReportTable(id, <ReportRow>[
          ..._section(RowWord.income, RowWord.totalIncome, s.income),
          ..._section(RowWord.goods, RowWord.totalGoods, s.goods, isCost: true),
          if (s.goods.lines.isNotEmpty) ReportRow(RowKind.sum, _two(s.gross), word: RowWord.gross),
          ..._section(RowWord.expenses, RowWord.totalExpenses, s.expenses, isCost: true),
          ReportRow(RowKind.result, _two(s.net), word: s.net.amount < 0 ? RowWord.loss : RowWord.profit),
        ]),
      ReportId.balance => ReportTable(
          id,
          <ReportRow>[
            ..._section(RowWord.has, RowWord.totalHas, s.assets),
            ..._section(RowWord.owes, RowWord.totalOwed, s.owed),
            ..._section(RowWord.share, RowWord.totalShare, s.equity),
            ReportRow(RowKind.sum, _two(s.openProfit), word: RowWord.openProfit),
            ReportRow(
                RowKind.result,
                <double?>[
                  roundMoney(s.owed.sum.amount + s.equity.sum.amount + s.openProfit.amount),
                  s.openProfit.before == null
                      ? null
                      : roundMoney((s.owed.sum.before ?? 0) + (s.equity.sum.before ?? 0) + s.openProfit.before!),
                ],
                word: RowWord.owedAndShare),
          ],
          warn: !s.sheetBalanced),
      ReportId.cash => ReportTable(
          id,
          <ReportRow>[
            ReportRow(RowKind.sum, <double?>[s.cashStart], word: RowWord.cashStart),
            for (final ({String bucket, double amount}) m in s.cashMoves)
              ReportRow(RowKind.line, <double?>[m.amount], bucket: m.bucket),
            ReportRow(RowKind.result, <double?>[s.cashEnd], word: RowWord.cashEnd),
          ],
          warn: !s.cashBalanced),
      ReportId.trial => _trial(s.trial),
    };

List<double?> _two(Sum s) => <double?>[s.amount, s.before];

List<ReportRow> _section(RowWord head, RowWord sum, Section x, {bool isCost = false}) => x.lines.isEmpty
    ? const <ReportRow>[]
    : <ReportRow>[
        ReportRow(RowKind.head, const <double?>[], word: head),
        for (final AccountLine l in x.lines)
          ReportRow(RowKind.line, <double?>[l.amount, l.before], name: l.name, code: l.code, isCost: isCost),
        ReportRow(RowKind.sum, _two(x.sum), word: sum, isCost: isCost),
      ];

ReportTable _trial(List<TrialLine> all) {
  double sum(double Function(TrialLine) of) => roundMoney(all.fold(0, (double a, TrialLine x) => a + of(x)));
  final double opening = sum((TrialLine x) => x.opening);
  final double debit = sum((TrialLine x) => x.debit);
  final double credit = sum((TrialLine x) => x.credit);
  final double closing = sum((TrialLine x) => x.closing);
  return ReportTable(
      ReportId.trial,
      <ReportRow>[
        for (final TrialLine x in all)
          ReportRow(RowKind.line, <double?>[x.opening, x.debit, x.credit, x.closing], name: x.name, code: x.code),
        ReportRow(RowKind.result, <double?>[opening, debit, credit, closing], word: RowWord.total),
      ],
      warn: closing != 0 || debit != credit);
}
