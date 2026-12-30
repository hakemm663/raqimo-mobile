import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import 'accounts.dart';
import 'accounts_repository.dart';

/// [savedAt] is set when there is no connection and this is the copy on the phone.
typedef BooksAnswer = ({Books books, DateTime? savedAt, Span? savedSpan});
typedef StatementsAnswer = ({Statements statements, DateTime? savedAt});

class GetBooks {
  const GetBooks(this._repository);
  final AccountsRepository _repository;

  Future<Either<Failure, BooksAnswer>> call() async {
    final Either<Failure, Books> r = await _repository.getBooks();
    if (r.getLeft().toNullable() case NetworkFailure()) {
      final SavedAccounts? saved = await _repository.getSaved();
      if (saved != null) return right((books: saved.books, savedAt: saved.at, savedSpan: saved.statements.span));
    }
    return r.map((Books b) => (books: b, savedAt: null, savedSpan: null));
  }
}

class StartBooks {
  const StartBooks(this._repository);
  final AccountsRepository _repository;
  Future<Either<Failure, Books>> call() => _repository.start();
}

class GetStatements {
  const GetStatements(this._repository);
  final AccountsRepository _repository;

  /// Without a connection the saved copy answers, but only for the same days.
  Future<Either<Failure, StatementsAnswer>> call(Books books, Span span) async {
    final Either<Failure, Statements> r = await _repository.getStatements(books, span);
    if (r.getLeft().toNullable() case NetworkFailure()) {
      final SavedAccounts? saved = await _repository.getSaved();
      if (saved != null && saved.statements.span == span) {
        return right((statements: saved.statements, savedAt: saved.at));
      }
    }
    return r.map((Statements s) => (statements: s, savedAt: null));
  }
}

class GetLedger {
  const GetLedger(this._repository);
  final AccountsRepository _repository;
  Future<Either<Failure, Page<LedgerRow>>> call(String code, Span span, {int offset = 0}) =>
      _repository.getLedger(code, span, offset: offset);
}

class GetAccounts {
  const GetAccounts(this._repository);
  final AccountsRepository _repository;
  Future<Either<Failure, List<Account>>> call() => _repository.getAccounts();
}

class GetJournal {
  const GetJournal(this._repository);
  final AccountsRepository _repository;
  static const int page = 50;
  Future<Either<Failure, Page<Entry>>> call(Span span, {int offset = 0}) =>
      _repository.getJournal(span, offset: offset, limit: page);
}

/// All entries of a period, page by page. When a page is missing there is no
/// answer at all: half a journal must never look whole.
class GetWholeJournal {
  const GetWholeJournal(this._repository);
  final AccountsRepository _repository;
  static const int page = 200;
  static const String changed = 'journal_changed';
  static const String stoppedCode = 'stopped';

  Future<Either<Failure, List<Entry>>> call(
    Span span, {
    void Function(int read, int total)? onRead,
    bool Function()? stopped,
  }) async {
    final Map<String, Entry> all = <String, Entry>{};
    int total = 1;
    for (int offset = 0; offset < total; offset += page) {
      if (stopped?.call() ?? false) return left(const ServerFailure(code: stoppedCode));
      final Either<Failure, Page<Entry>> r = await _repository.getJournal(span, offset: offset, limit: page);
      final Page<Entry>? answer = r.toNullable();
      if (answer == null) return left(r.getLeft().toNullable()!);
      total = answer.total;
      for (final Entry e in answer.rows) {
        all[e.id] = e;
      }
      onRead?.call(all.length, total);
    }
    // An entry written while reading moves the pages: one could be missing.
    if (all.length < total) return left(const ServerFailure(code: changed));
    return right(all.values.toList());
  }
}

/// One entry with its lines. The server has no address for a single entry, so
/// it is looked up in the journal of its day.
class GetEntry {
  const GetEntry(this._whole);
  final GetWholeJournal _whole;

  Future<Either<Failure, Entry>> call(String id, DateTime day) async =>
      (await _whole(Span(day, day))).flatMap((List<Entry> all) {
        for (final Entry e in all) {
          if (e.id == id) return right(e);
        }
        return left(const ServerFailure(code: GetWholeJournal.changed));
      });
}

/// The invoice, order or expense behind an entry. Null when it was removed.
class GetDocument {
  const GetDocument(this._repository);
  final AccountsRepository _repository;

  static bool has(Entry e) =>
      e.sourceId != null && const <String>{'invoice', 'payment', 'order', 'expense', 'expense_paid'}.contains(e.source);

  Future<Either<Failure, SourceDocument?>> call(Entry e) async {
    final String? id = e.sourceId;
    if (id == null) return right(null);
    return switch (e.source) {
      'invoice' => right(InvoiceDocument(id)),
      'order' => right(OrderDocument(id)),
      'payment' => (await _repository.invoiceOfPayment(id, e.docDay))
          .map((String? invoice) => invoice == null ? null : InvoiceDocument(invoice)),
      'expense' || 'expense_paid' => await _repository.getExpense(id, e.docDay),
      _ => right(null),
    };
  }
}

class GetChecks {
  const GetChecks(this._repository);
  final AccountsRepository _repository;
  Future<Either<Failure, Checks>> call(DateTime to) => _repository.getChecks(to);
}

class CloseMonth {
  const CloseMonth(this._repository);
  final AccountsRepository _repository;
  Future<Either<Failure, Books>> call(DateTime month) => _repository.close(month);
}

class ReopenMonth {
  const ReopenMonth(this._repository);
  final AccountsRepository _repository;
  static const int shortestReason = 5;
  Future<Either<Failure, Books>> call(DateTime month, String reason) => _repository.reopen(month, reason.trim());
}

/// Everything the file for the accountant holds.
typedef AccountantData = ({Books books, Statements statements, List<Account> accounts, List<Entry> entries});

class GetForAccountant {
  const GetForAccountant(this._repository, this._whole);
  final AccountsRepository _repository;
  final GetWholeJournal _whole;

  /// Read fresh from the server. One part that fails means no file.
  Future<Either<Failure, AccountantData>> call(
    Books books,
    Span span, {
    void Function(int read, int total)? onRead,
    bool Function()? stopped,
  }) async {
    final (Either<Failure, Statements> s, Either<Failure, List<Account>> a, Either<Failure, List<Entry>> j) = await (
      _repository.getStatements(books, span),
      _repository.getAccounts(),
      _whole(span, onRead: onRead, stopped: stopped),
    ).wait;
    return s.flatMap((Statements statements) => a.flatMap((List<Account> accounts) =>
        j.map((List<Entry> entries) => (books: books, statements: statements, accounts: accounts, entries: entries))));
  }
}
