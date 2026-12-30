import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/xlsx.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';

/// A finished file. [parts] counts sheets, or the pages of a PDF.
typedef MadeFile = ({String name, Uint8List bytes, String mimeType, int parts, int? rows});

sealed class ExportState {
  const ExportState();
}

class ExportIdle extends ExportState {
  const ExportIdle();
}

/// [total] is 0 until the server has said how many entries there are.
class ExportBusy extends ExportState {
  const ExportBusy([this.read = 0, this.total = 0]);
  final int read;
  final int total;
}

class ExportFailed extends ExportState {
  const ExportFailed(this.failure);
  final Failure failure;
}

class ExportDone extends ExportState {
  const ExportDone(this.file);
  final MadeFile file;
}

typedef Sheets<T> = List<XlsxSheet> Function(T data);

/// Makes one file at a time. Leaving or cancelling drops the work.
class ExportCubit extends Cubit<ExportState> {
  ExportCubit(this._all, this._statements, this._journal, this._accounts) : super(const ExportIdle());
  final GetForAccountant _all;
  final GetStatements _statements;
  final GetWholeJournal _journal;
  final GetAccounts _accounts;
  int _turn = 0;

  static const String xlsxType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  void cancel() {
    _turn++;
    emit(const ExportIdle());
  }

  Future<void> forAccountant(Books books, Span span, String name, Sheets<AccountantData> sheets) =>
      _run((void Function(int, int) onRead, bool Function() stopped) async =>
          _xlsx(name, (await _all(books, span, onRead: onRead, stopped: stopped)).map(sheets)));

  Future<void> journal(Span span, String name, Sheets<(List<Entry>, List<Account>)> sheets) =>
      _run((void Function(int, int) onRead, bool Function() stopped) async {
        final (Either<Failure, List<Entry>> j, Either<Failure, List<Account>> a) =
            await (_journal(span, onRead: onRead, stopped: stopped), _accounts()).wait;
        return _xlsx(
            name, j.flatMap((List<Entry> entries) => a.map((List<Account> accounts) => sheets((entries, accounts)))));
      });

  Future<void> statements(Books books, Span span, String name, Sheets<Statements> sheets) =>
      _run((_, __) async => _xlsx(name, (await _fresh(books, span)).map(sheets)));

  /// Nothing to read: the months are on the screen already.
  Future<void> ready(String name, List<XlsxSheet> sheets) => _run((_, __) => _xlsx(name, right(sheets)));

  Future<void> pdf(Books books, Span span, Future<MadeFile> Function(Statements s) draw) =>
      _run((_, __) async => switch (await _fresh(books, span)) {
            Right<Failure, Statements>(:final Statements value) => right(await draw(value)),
            Left<Failure, Statements>(:final Failure value) => left(value),
          });

  /// A file is sent to other people, so it is never made from a saved copy.
  Future<Either<Failure, Statements>> _fresh(Books books, Span span) async => (await _statements(books, span))
      .flatMap((StatementsAnswer a) => a.savedAt == null ? right(a.statements) : left(const NetworkFailure()));

  Future<Either<Failure, MadeFile>> _xlsx(String name, Either<Failure, List<XlsxSheet>> sheets) async {
    switch (sheets) {
      case Left<Failure, List<XlsxSheet>>(:final Failure value):
        return left(value);
      case Right<Failure, List<XlsxSheet>>(:final List<XlsxSheet> value):
        return right((
          name: '$name.xlsx',
          bytes: await _build(value),
          mimeType: xlsxType,
          parts: value.length,
          rows: value.fold<int>(0, (int n, XlsxSheet s) => n + s.rows.length),
        ));
    }
  }

  // Static: what is sent to the isolate must not drag the cubit along.
  static Future<Uint8List> _build(List<XlsxSheet> sheets) => Isolate.run(() => makeXlsx(sheets));

  Future<void> _run(
      Future<Either<Failure, MadeFile>> Function(void Function(int, int) onRead, bool Function() stopped) job) async {
    final int turn = ++_turn;
    bool stopped() => isClosed || turn != _turn;
    emit(const ExportBusy());
    ExportState end;
    try {
      end = (await job((int read, int total) {
        if (!stopped()) emit(ExportBusy(read, total));
      }, stopped))
          .fold(ExportFailed.new, ExportDone.new);
    } catch (e) {
      end = ExportFailed(UnknownFailure(debugMessage: '${e.runtimeType}'));
    }
    if (!stopped()) emit(end);
  }
}
