import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/accounts/data/accounts_models.dart';
import 'package:raqimo/features/accounts/domain/accounts.dart';
import 'package:raqimo/features/accounts/domain/accounts_repository.dart';

/// A shop that does not exist: sold for 10,000, bought for 4,000, spent 3,500.
const String statementsJson = '''
{"period":{"from":"2026-12-01","to":"2026-12-31"},
"profitLoss":{
 "income":{"total":10000,"before":8000,"lines":[
  {"code":"4000","name":{"en":"Sales","ar":"المبيعات"},"amount":9400,"before":8000},
  {"code":"4900","name":{"en":"Other income","ar":"إيرادات أخرى"},"amount":600,"before":0}]},
 "goods":{"total":4000,"before":3000,"lines":[{"code":"5000","name":{"en":"Cost of goods sold","ar":"تكلفة البضاعة المباعة"},"amount":4000,"before":3000}]},
 "gross":{"amount":6000,"before":5000},
 "expenses":{"total":3500,"before":3000,"lines":[
  {"code":"6100","name":{"en":"Rent","ar":"الإيجار"},"amount":2500,"before":2500},
  {"code":"6200","name":{"en":"Salaries","ar":"المرتبات"},"amount":1000,"before":500}]},
 "net":{"amount":2500,"before":2000}},
"balanceSheet":{
 "assets":{"total":12000.5,"before":9000,"lines":[
  {"code":"1010","name":{"en":"Cash","ar":"النقدية"},"amount":7000.5,"before":6000},
  {"code":"1020","name":{"en":"Bank","ar":"البنك"},"amount":3500,"before":2000},
  {"code":"1100","name":{"en":"Customers","ar":"العملاء"},"amount":1500,"before":1000}]},
 "owed":{"total":2000.5,"before":1500,"lines":[{"code":"2010","name":{"en":"Suppliers","ar":"الموردون"},"amount":2000.5,"before":1500}]},
 "equity":{"total":5000,"before":5000,"lines":[{"code":"3000","name":{"en":"Capital","ar":"رأس المال"},"amount":5000,"before":5000}]},
 "openProfit":{"amount":5000,"before":2500},"balanced":true},
"cashFlow":{"start":8000,"moves":[{"bucket":"customers","amount":9000},{"bucket":"suppliers","amount":-3999.5},{"bucket":"expenses","amount":-2500}],"end":10500.5,"balanced":true},
"vat":{"onSales":1400,"onPurchases":560,"toPay":840},
"trialBalance":[
 {"code":"1010","name":{"en":"Cash","ar":"النقدية"},"opening":6000,"debit":5000.5,"credit":4000,"closing":7000.5},
 {"code":"4000","name":{"en":"Sales","ar":"المبيعات"},"opening":-6000,"debit":0,"credit":1000.5,"closing":-7000.5}],
"ageing":{"customers":{"total":1500,"d90":0},"suppliers":{"total":2000.5,"d90":700}}}''';

Map<String, dynamic> bookJson({String? closed}) => <String, dynamic>{
      'on': true,
      'start': '2026-10-01',
      'today': '2026-12-20',
      'currency': 'EGP',
      'closedThrough': closed,
      'lockedThrough': null,
      'problems': 0,
      'yearMonth': 1,
    };

Map<String, dynamic> entryJson(int n, {String? memo, String source = 'invoice', String? by}) => <String, dynamic>{
      'id': 'e$n',
      'entry_no': n,
      'entry_date': '2026-12-${'${1 + n % 28}'.padLeft(2, '0')}',
      'doc_date': '2026-12-01',
      'source': source,
      'source_id': 's$n',
      'kind': 'entry',
      'memo': memo ?? 'Invoice INV-$n',
      'by_name': by,
      'lines': <Map<String, dynamic>>[
        <String, dynamic>{'code': '1100', 'debit': 100.25, 'credit': 0},
        <String, dynamic>{'code': '4000', 'debit': 0, 'credit': 100.25},
      ],
    };

final Books sampleBooks = booksFromJson(bookJson());
final Statements sampleStatements = statementsFromJson(jsonDecode(statementsJson) as Map<String, dynamic>);
final Span december = Span(DateTime.utc(2026, 12), DateTime.utc(2026, 12, 31));
final List<Account> sampleAccounts = <Account>[
  for (final TrialLine t in sampleStatements.trial) Account(t.code, t.name),
  Account('1100', sampleStatements.assets.lines.last.name),
];

class FakeAccounts implements AccountsRepository {
  Failure? fails;

  /// Only the page of the journal that starts here fails.
  int? failsAt;
  Books books = sampleBooks;
  Statements statements = sampleStatements;
  SavedAccounts? saved;
  List<Entry> entries = <Entry>[
    entryFromJson(entryJson(3, memo: 'Bought tape', source: 'expense', by: 'Test Person')),
    entryFromJson(entryJson(2)),
    entryFromJson(entryJson(1)),
  ];
  Checks checks = checksFromJson(<String, dynamic>{
    'balanced': true,
    'problems': 0,
    'customersMatch': true,
    'stockMatch': false,
    'cash': 7000.5,
    'bank': 3500,
    'billsUnpaid': 2000.5,
    'vatToPay': 840,
    'productsWithoutCost': 2,
    'openingGiven': true,
  });
  final List<String> calls = <String>[];

  Future<Either<Failure, T>> _give<T>(T value, [String? call]) async {
    if (call != null) calls.add(call);
    return fails == null ? right(value) : left(fails!);
  }

  @override
  Future<Either<Failure, Books>> getBooks() => _give(books);
  @override
  Future<Either<Failure, Books>> start() => _give(sampleBooks, 'start');
  @override
  Future<Either<Failure, Statements>> getStatements(Books books, Span span) =>
      _give(statements, 'statements ${dayText(span.from)} ${dayText(span.to)}');
  @override
  Future<SavedAccounts?> getSaved() async => saved;
  @override
  Future<Either<Failure, List<Account>>> getAccounts() => _give(sampleAccounts);
  @override
  Future<Either<Failure, Page<LedgerRow>>> getLedger(String code, Span span, {required int offset}) => _give((
        rows: <LedgerRow>[
          ledgerRowFromJson(<String, dynamic>{
            'entry_id': 'e3',
            'entry_no': 3,
            'entry_date': '2026-12-04',
            'memo': 'Bought tape',
            'debit': 100.25,
            'credit': 0,
            'balance': 100.25,
          }, code),
        ],
        total: 1,
      ), 'ledger $code');
  @override
  Future<Either<Failure, Page<Entry>>> getJournal(Span span, {required int offset, required int limit}) async {
    calls.add('journal $offset $limit');
    if (offset == failsAt) return left(const NetworkFailure());
    return _give((rows: entries.skip(offset).take(limit).toList(), total: entries.length));
  }

  @override
  Future<Either<Failure, Checks>> getChecks(DateTime to) => _give(checks, 'checks ${dayText(to)}');
  @override
  Future<Either<Failure, Books>> close(DateTime month) async {
    calls.add('close ${dayText(month)}');
    return fails == null ? right(books = booksFromJson(bookJson(closed: '2026-10-31'))) : left(fails!);
  }

  @override
  Future<Either<Failure, Books>> reopen(DateTime month, String reason) async {
    calls.add('reopen ${dayText(month)} $reason');
    return fails == null ? right(books = sampleBooks) : left(fails!);
  }

  @override
  Future<Either<Failure, String?>> invoiceOfPayment(String id, DateTime day) => _give('inv-of-$id');
  @override
  Future<Either<Failure, ExpenseDocument?>> getExpense(String id, DateTime day) => _give(ExpenseDocument(
      id: id,
      description: 'Bought tape',
      category: 'supplies',
      amount: 100.25,
      currency: 'EGP',
      day: day,
      hasReceipt: false));
}
