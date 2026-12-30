import 'package:fpdart/fpdart.dart';

import '../../../core/api/guard_api.dart';
import '../../../core/cache/snapshot_store.dart';
import '../../../core/error/failures.dart';
import '../domain/accounts.dart';
import '../domain/accounts_repository.dart';
import 'accounts_models.dart';
import 'accounts_remote_data_source.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  AccountsRepositoryImpl(this._remote, this._saved, {DateTime Function() now = DateTime.now}) : _now = now;
  final AccountsRemoteDataSource _remote;
  final SnapshotStore _saved;
  final DateTime Function() _now;

  /// One copy, of what was open last.
  static const String _key = 'accounts.last';
  Map<String, dynamic>? _books;

  @override
  Future<Either<Failure, Books>> getBooks() => guardApi(() async => booksFromJson(_books = await _remote.getBooks()));

  @override
  Future<Either<Failure, Statements>> getStatements(Books books, Span span) => guardApi(() async {
        final SnapshotScope scope = _saved.scope;
        final Map<String, dynamic> json = await _remote.getStatements(span);
        final Statements s = statementsFromJson(json);
        if (_books case final Map<String, dynamic> b) {
          await _saved.write(_key, <String, dynamic>{'at': _now().toIso8601String(), 'books': b, 'statements': json},
              scope: scope);
        }
        return s;
      });

  @override
  Future<SavedAccounts?> getSaved() async {
    final Object? json = await _saved.read(_key);
    if (json is! Map<String, dynamic>) return null;
    try {
      return (
        books: booksFromJson(json['books'] as Map<String, dynamic>),
        statements: statementsFromJson(json['statements'] as Map<String, dynamic>),
        at: DateTime.parse(json['at'] as String),
      );
    } catch (_) {
      return null; // Written by an older version.
    }
  }

  @override
  Future<Either<Failure, Books>> start() => guardApi(_remote.start);
  @override
  Future<Either<Failure, List<Account>>> getAccounts() => guardApi(_remote.getAccounts);
  @override
  Future<Either<Failure, Page<LedgerRow>>> getLedger(String code, Span span, {required int offset}) =>
      guardApi(() => _remote.getLedger(code, span, offset));
  @override
  Future<Either<Failure, Page<Entry>>> getJournal(Span span, {required int offset, required int limit}) =>
      guardApi(() => _remote.getJournal(span, offset, limit));
  @override
  Future<Either<Failure, Checks>> getChecks(DateTime to) => guardApi(() => _remote.getChecks(to));
  @override
  Future<Either<Failure, Books>> close(DateTime month) => guardApi(() => _remote.close(month));
  @override
  Future<Either<Failure, Books>> reopen(DateTime month, String reason) => guardApi(() => _remote.reopen(month, reason));
  @override
  Future<Either<Failure, String?>> invoiceOfPayment(String paymentId, DateTime day) =>
      guardApi(() => _remote.invoiceOfPayment(paymentId, day));
  @override
  Future<Either<Failure, ExpenseDocument?>> getExpense(String id, DateTime day) =>
      guardApi(() => _remote.getExpense(id, day));
}
