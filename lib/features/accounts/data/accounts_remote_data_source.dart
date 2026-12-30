import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../domain/accounts.dart';
import 'accounts_models.dart';

class AccountsRemoteDataSource {
  const AccountsRemoteDataSource(this._client);
  final BackendApiClient _client;

  static Map<String, String?> _days(Span s) => <String, String?>{'from': dayText(s.from), 'to': dayText(s.to)};
  static Map<String, dynamic> _month(DateTime d) => <String, dynamic>{'month': dayText(d)};

  /// Raw, so that the same answer can be saved on the phone.
  Future<Map<String, dynamic>> getBooks() async => unwrapObject(await _client.get('/accounting/state'));
  Future<Map<String, dynamic>> getStatements(Span s) async => unwrapObject(
      await _client.get('/accounting/statements', query: <String, String?>{..._days(s), 'compare': 'true'}));

  Future<Books> start() async =>
      booksFromJson(unwrapObject(await _client.post('/accounting/start', body: <String, dynamic>{})));
  Future<Books> close(DateTime month) async =>
      booksFromJson(unwrapObject(await _client.post('/accounting/close', body: _month(month))));
  Future<Books> reopen(DateTime month, String reason) async => booksFromJson(unwrapObject(
      await _client.post('/accounting/reopen', body: <String, dynamic>{..._month(month), 'reason': reason})));

  Future<List<Account>> getAccounts() async => <Account>[
        for (final Map<String, dynamic> a
            in unwrapList(await _client.get('/accounting/accounts')).cast<Map<String, dynamic>>())
          accountFromJson(a),
      ];

  Future<Page<LedgerRow>> getLedger(String code, Span s, int offset) async => pageFromJson(
      await _client.get('/accounting/accounts/$code',
          query: <String, String?>{..._days(s), 'limit': '200', 'offset': '$offset'}) as Map<String, dynamic>,
      (Map<String, dynamic> j) => ledgerRowFromJson(j, code));

  Future<Page<Entry>> getJournal(Span s, int offset, int limit) async => pageFromJson(
      await _client.get('/accounting/journal',
          query: <String, String?>{..._days(s), 'limit': '$limit', 'offset': '$offset'}) as Map<String, dynamic>,
      entryFromJson);

  Future<Checks> getChecks(DateTime to) async => checksFromJson(
      unwrapObject(await _client.get('/accounting/checks', query: <String, String?>{'to': dayText(to)})));

  /// Neither payments nor expenses can be asked for by id, so they are looked
  /// up among those of the day. A payment is stored with its hour in UTC, so
  /// the days around it count too.
  Future<Map<String, dynamic>?> _find(String path, String id, DateTime day) async {
    final Span near = Span(day.subtract(const Duration(days: 1)), day.add(const Duration(days: 1)));
    for (final dynamic x in await _client.getAll(path, query: _days(near))) {
      if (x is Map<String, dynamic> && x['id'] == id) return x;
    }
    return null;
  }

  Future<String?> invoiceOfPayment(String id, DateTime day) async =>
      (await _find('/payments', id, day))?['invoice_id'] as String?;
  Future<ExpenseDocument?> getExpense(String id, DateTime day) async {
    final Map<String, dynamic>? j = await _find('/expenses', id, day);
    return j == null ? null : expenseFromJson(j);
  }
}
