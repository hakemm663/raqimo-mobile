import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/utils/bi_text.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';

/// [savedAt]: no connection, this is the copy of that time, of [savedSpan].
typedef BooksView = ({Books books, bool isOwner, String? business, DateTime? savedAt, Span? savedSpan});

class BooksCubit extends LoadCubit<BooksView> {
  BooksCubit(super._access, this._get, this._start, this._close, this._reopen);
  final GetBooks _get;
  final StartBooks _start;
  final CloseMonth _close;
  final ReopenMonth _reopen;

  @override
  Future<Either<Failure, BooksView>> fetch(WorkspaceAccess? access) async {
    if (access != null && !access.seesBooks) return left(const ServerFailure(code: 'books_role'));
    return (await _get()).map((BooksAnswer a) => (
          books: a.books,
          isOwner: access?.role == WorkRole.owner,
          business: access?.businessName,
          savedAt: a.savedAt,
          savedSpan: a.savedSpan,
        ));
  }

  /// Null when it worked.
  Future<Failure?> start() => _change(_start());
  Future<Failure?> closeMonth(DateTime month) => _change(_close(month));
  Future<Failure?> reopenMonth(DateTime month, String reason) => _change(_reopen(month, reason));

  Future<Failure?> _change(Future<Either<Failure, Books>> call) async => (await call).fold((Failure f) => f, (Books b) {
        if (state case LoadDone<BooksView>(:final BooksView data) when !isClosed) {
          emit(LoadDone<BooksView>((
            books: b,
            isOwner: data.isOwner,
            business: data.business,
            savedAt: null,
            savedSpan: null,
          )));
        }
        return null;
      });
}

/// The statements of one period.
class StatementsCubit extends LoadCubit<StatementsAnswer> {
  StatementsCubit(super._access, this._get, this.books, Span? first)
      : span = first ?? periodOf(PeriodKind.month, books.today!),
        kind = PeriodKind.month {
    if (span != periodOf(PeriodKind.month, span.from)) kind = PeriodKind.own;
  }
  final GetStatements _get;
  final Books books;
  Span span;
  PeriodKind kind;

  bool get hasEarlier => kind != PeriodKind.own && span.from.isAfter(books.start!);
  bool get hasLater => kind != PeriodKind.own && span.to.isBefore(books.today!);

  /// The same place in time, seen as a month, quarter or year.
  Future<void> show(PeriodKind to) {
    final DateTime day = span.to.isAfter(books.today!) ? books.today! : span.to;
    kind = to;
    span = periodOf(to, day, yearMonth: books.yearMonth);
    return load();
  }

  Future<void> showDays(Span days) {
    kind = PeriodKind.own;
    span = days;
    return load();
  }

  Future<void> move(int by) {
    span = periodOf(kind, DateTime.utc(span.from.year, span.from.month + by * kind.months), yearMonth: books.yearMonth);
    return load();
  }

  @override
  Future<Either<Failure, StatementsAnswer>> fetch(WorkspaceAccess? access) => _get(books, span);
}

class LedgerView {
  const LedgerView(this.rows, this.total, {this.busy = false});
  final List<LedgerRow> rows;
  final int total;
  final bool busy;
  bool get hasMore => rows.length < total;
}

/// Every movement of one account.
class LedgerCubit extends LoadCubit<LedgerView> {
  LedgerCubit(super._access, this._get, this.code, this.span);
  final GetLedger _get;
  final String code;
  final Span span;

  @override
  Future<Either<Failure, LedgerView>> fetch(WorkspaceAccess? access) async =>
      (await _get(code, span)).map((Page<LedgerRow> p) => LedgerView(p.rows, p.total));

  /// Null when it worked.
  Future<Failure?> more() async {
    final LoadState<LedgerView> s = state;
    if (s is! LoadDone<LedgerView> || s.data.busy || !s.data.hasMore) return null;
    final LedgerView v = s.data;
    emit(LoadDone<LedgerView>(LedgerView(v.rows, v.total, busy: true)));
    final Either<Failure, Page<LedgerRow>> r = await _get(code, span, offset: v.rows.length);
    if (isClosed) return null;
    return r.fold((Failure f) {
      emit(LoadDone<LedgerView>(v));
      return f;
    }, (Page<LedgerRow> p) {
      emit(LoadDone<LedgerView>(LedgerView(<LedgerRow>[...v.rows, ...p.rows], p.total)));
      return null;
    });
  }
}

class JournalView {
  const JournalView(this.entries, this.total, this.names, {this.query = '', this.busy = false});
  final List<Entry> entries;
  final int total;
  final Map<String, BiText> names;
  final String query;
  final bool busy;
  bool get hasMore => entries.length < total;

  JournalView copyWith({List<Entry>? entries, int? total, String? query, bool? busy}) =>
      JournalView(entries ?? this.entries, total ?? this.total, names,
          query: query ?? this.query, busy: busy ?? this.busy);

  /// What matches [query]: number, words, person, amount or account.
  List<Entry> get shown {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return entries;
    final String number = q.replaceAll(',', '');
    bool hit(Entry e) =>
        '${e.number}' == number ||
        e.memo.toLowerCase().contains(q) ||
        (e.by ?? '').toLowerCase().contains(q) ||
        e.lines.any((EntryLine x) {
          final BiText? name = names[x.code];
          return x.code == number ||
              (x.debit + x.credit).toStringAsFixed(2).startsWith(number) ||
              (name != null && (name.en.toLowerCase().contains(q) || name.ar.contains(q)));
        });
    return <Entry>[
      for (final Entry e in entries)
        if (hit(e)) e
    ];
  }
}

class JournalCubit extends LoadCubit<JournalView> {
  JournalCubit(super._access, this._page, this._whole, this._accounts, this.span);
  final GetJournal _page;
  final GetWholeJournal _whole;
  final GetAccounts _accounts;
  final Span span;

  @override
  Future<Either<Failure, JournalView>> fetch(WorkspaceAccess? access) async {
    final (Either<Failure, Page<Entry>> page, Either<Failure, List<Account>> accounts) =
        await (_page(span), _accounts()).wait;
    return page.flatMap((Page<Entry> p) => accounts.map((List<Account> a) =>
        JournalView(p.rows, p.total, <String, BiText>{for (final Account x in a) x.code: x.name})));
  }

  JournalView? get _view => switch (state) { LoadDone<JournalView>(:final JournalView data) => data, _ => null };

  /// Null when it worked.
  Future<Failure?> more() async {
    final JournalView? v = _view;
    if (v == null || v.busy || !v.hasMore) return null;
    emit(LoadDone<JournalView>(v.copyWith(busy: true)));
    return _add((await _page(span, offset: v.entries.length)));
  }

  /// The server cannot search the journal, so the whole period is read first.
  /// Searching only what is on the screen would say "nothing" too early.
  Future<Failure?> search(String query) async {
    final JournalView? v = _view;
    if (v == null) return null;
    final bool read = query.trim().isNotEmpty && v.hasMore && !v.busy;
    emit(LoadDone<JournalView>(v.copyWith(query: query, busy: read || v.busy)));
    if (!read) return null;
    return _add((await _whole(span)).map((List<Entry> all) => (rows: all, total: all.length)));
  }

  Failure? _add(Either<Failure, Page<Entry>> r) {
    final JournalView? v = _view;
    if (v == null || isClosed) return null;
    return r.fold((Failure f) {
      emit(LoadDone<JournalView>(v.copyWith(busy: false)));
      return f;
    }, (Page<Entry> p) {
      final Set<String> have = <String>{for (final Entry e in v.entries) e.id};
      final List<Entry> all = <Entry>[
        ...v.entries,
        for (final Entry e in p.rows)
          if (!have.contains(e.id)) e
      ];
      emit(LoadDone<JournalView>(v.copyWith(entries: all, total: p.total, busy: false)));
      return null;
    });
  }
}

/// The checks of the month to close next, or of today.
class ChecksCubit extends LoadCubit<Checks> {
  ChecksCubit(super._access, this._get, this.to);
  final GetChecks _get;
  final DateTime to;

  @override
  Future<Either<Failure, Checks>> fetch(WorkspaceAccess? access) => _get(to);
}
