import '../../../core/utils/bi_text.dart';
import '../domain/accounts.dart';

double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
int _i(dynamic v) => _n(v).toInt();
DateTime? _day(dynamic v) => v == null ? null : dayOf('$v');
Map<String, dynamic> _map(dynamic v) => (v as Map<dynamic, dynamic>).cast<String, dynamic>();
List<Map<String, dynamic>> _list(dynamic v) =>
    <Map<String, dynamic>>[for (final dynamic x in v as List<dynamic>? ?? const <dynamic>[]) _map(x)];

Books booksFromJson(Map<String, dynamic> j) => Books(
      on: j['on'] as bool,
      start: _day(j['start']),
      today: _day(j['today']),
      currency: j['currency'] as String? ?? 'EGP',
      closedThrough: _day(j['closedThrough']),
      lockedThrough: _day(j['lockedThrough']),
      problems: _i(j['problems']),
      yearMonth: j['yearMonth'] == null ? 1 : _i(j['yearMonth']),
    );

Statements statementsFromJson(Map<String, dynamic> j) {
  double? before(Map<String, dynamic> x) => x['before'] == null ? null : _n(x['before']);
  Sum sum(dynamic v) => (amount: _n(_map(v)['amount']), before: before(_map(v)));
  Section section(dynamic v) {
    final Map<String, dynamic> x = _map(v);
    return Section(
      <AccountLine>[
        for (final Map<String, dynamic> l in _list(x['lines']))
          AccountLine('${l['code']}', BiText.fromJson(l['name']), _n(l['amount']), before(l)),
      ],
      (amount: _n(x['total']), before: before(x)),
    );
  }

  final Map<String, dynamic> profit = _map(j['profitLoss']);
  final Map<String, dynamic> sheet = _map(j['balanceSheet']);
  final Map<String, dynamic> cash = _map(j['cashFlow']);
  final Map<String, dynamic> vat = _map(j['vat']);
  final Map<String, dynamic> suppliers = _map(_map(j['ageing'])['suppliers']);
  final Map<String, dynamic> period = _map(j['period']);
  return Statements(
    span: Span(dayOf('${period['from']}'), dayOf('${period['to']}')),
    income: section(profit['income']),
    goods: section(profit['goods']),
    gross: sum(profit['gross']),
    expenses: section(profit['expenses']),
    net: sum(profit['net']),
    assets: section(sheet['assets']),
    owed: section(sheet['owed']),
    equity: section(sheet['equity']),
    openProfit: sum(sheet['openProfit']),
    sheetBalanced: sheet['balanced'] == true,
    cashStart: _n(cash['start']),
    cashMoves: <({String bucket, double amount})>[
      for (final Map<String, dynamic> m in _list(cash['moves'])) (bucket: '${m['bucket']}', amount: _n(m['amount'])),
    ],
    cashEnd: _n(cash['end']),
    cashBalanced: cash['balanced'] == true,
    vatOnSales: _n(vat['onSales']),
    vatOnPurchases: _n(vat['onPurchases']),
    vatToPay: _n(vat['toPay']),
    trial: <TrialLine>[
      for (final Map<String, dynamic> l in _list(j['trialBalance']))
        TrialLine('${l['code']}', BiText.fromJson(l['name']), _n(l['opening']), _n(l['debit']), _n(l['credit']),
            _n(l['closing'])),
    ],
    suppliers: _n(suppliers['total']),
    suppliersOld: _n(suppliers['d90']),
  );
}

Account accountFromJson(Map<String, dynamic> j) =>
    Account('${j['code']}', BiText('${j['name'] ?? ''}', '${j['name_ar'] ?? ''}'));

/// What is owed, the owner's share and income grow on the credit side.
LedgerRow ledgerRowFromJson(Map<String, dynamic> j, String code) {
  final int side = RegExp('^[234]').hasMatch(code) ? -1 : 1;
  return LedgerRow(
    entryId: '${j['entry_id']}',
    number: _i(j['entry_no']),
    day: dayOf('${j['entry_date']}'),
    memo: '${j['memo'] ?? ''}',
    amount: roundMoney(side * (_n(j['debit']) - _n(j['credit']))) + 0.0,
    balance: roundMoney(side * _n(j['balance'])) + 0.0,
  );
}

Entry entryFromJson(Map<String, dynamic> j) => Entry(
      id: '${j['id']}',
      number: _i(j['entry_no']),
      day: dayOf('${j['entry_date']}'),
      docDay: dayOf('${j['doc_date'] ?? j['entry_date']}'),
      source: '${j['source']}',
      sourceId: j['source_id'] as String?,
      isReversal: j['kind'] == 'reversal',
      memo: '${j['memo'] ?? ''}',
      by: j['by_name'] as String?,
      lines: <EntryLine>[
        for (final Map<String, dynamic> l in _list(j['lines']))
          EntryLine('${l['code']}', _n(l['debit']), _n(l['credit'])),
      ],
    );

Page<T> pageFromJson<T>(Map<String, dynamic> j, T Function(Map<String, dynamic>) row) =>
    (rows: <T>[for (final Map<String, dynamic> x in _list(j['data'])) row(x)], total: _i(j['total']));

Checks checksFromJson(Map<String, dynamic> j) => Checks(
      balanced: j['balanced'] == true,
      problems: _i(j['problems']),
      customersMatch: j['customersMatch'] == true,
      stockMatch: j['stockMatch'] == true,
      cash: _n(j['cash']),
      bank: _n(j['bank']),
      wallets: _n(j['wallets']),
      cards: _n(j['cards']),
      billsUnpaid: _n(j['billsUnpaid']),
      vatToPay: _n(j['vatToPay']),
      productsWithoutCost: _i(j['productsWithoutCost']),
      otherCurrency: _i(j['otherCurrency']),
      openingGiven: j['openingGiven'] == true,
    );

ExpenseDocument expenseFromJson(Map<String, dynamic> j) => ExpenseDocument(
      id: '${j['id']}',
      description: '${j['description'] ?? ''}',
      category: j['category'] as String?,
      amount: _n(j['amount']),
      currency: j['currency'] as String? ?? 'EGP',
      day: dayOf('${j['spent_at']}'),
      hasReceipt: (j['receipt_path'] as String?)?.isNotEmpty ?? false,
    );
