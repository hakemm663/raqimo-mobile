import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/core/utils/xlsx.dart';
import 'package:raqimo/features/accounts/data/accounts_models.dart';
import 'package:raqimo/features/accounts/domain/accounts.dart';
import 'package:raqimo/features/accounts/domain/accounts_usecases.dart';
import 'package:raqimo/features/accounts/domain/statement_table.dart';
import 'package:raqimo/features/accounts/presentation/cubit/export_cubit.dart';
import 'package:raqimo/features/accounts/presentation/export/accounts_sheets.dart';
import 'package:raqimo/features/accounts/presentation/export/statement_pdf.dart';
import 'package:raqimo/l10n/app_localizations.dart';

import '../../support/screens.dart';
import 'accounts_fixture.dart';

/// The parts of a finished file, by name.
Map<String, String> unzip(Uint8List file) {
  final ByteData d = ByteData.sublistView(file);
  final Map<String, String> out = <String, String>{};
  int at = 0;
  while (d.getUint32(at, Endian.little) == 0x04034b50) {
    final int packed = d.getUint32(at + 18, Endian.little);
    final int name = d.getUint16(at + 26, Endian.little);
    final int body = at + 30 + name + d.getUint16(at + 28, Endian.little);
    final List<int> bytes = file.sublist(body, body + packed);
    out[utf8.decode(file.sublist(at + 30, at + 30 + name))] =
        utf8.decode(d.getUint16(at + 8, Endian.little) == 8 ? ZLibDecoder(raw: true).convert(bytes) : bytes);
    at = body + packed;
  }
  return out;
}

ReportRow row(ReportId id, RowWord w, [Statements? s]) =>
    tableOf(id, s ?? sampleStatements).rows.firstWhere((ReportRow r) => r.word == w);

void main() {
  final Directory? out = switch (Platform.environment['SCREENS_DIR']) { final String d => Directory(d), _ => null };
  late AppLocalizations en;
  late AppLocalizations ar;
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
    en = await AppLocalizations.delegate.load(const Locale('en'));
    ar = await AppLocalizations.delegate.load(const Locale('ar'));
  });
  tearDown(() => setNumberLanguage('en'));

  AccountantData data([List<Entry>? entries]) => (
        books: sampleBooks,
        statements: sampleStatements,
        accounts: sampleAccounts,
        entries: entries ?? FakeAccounts().entries,
      );

  group('periods and months', () {
    test('quarters and years follow the first month of the business year', () {
      expect(periodOf(PeriodKind.quarter, DateTime.utc(2026, 12, 9)),
          Span(DateTime.utc(2026, 10), DateTime.utc(2026, 12, 31)));
      expect(periodOf(PeriodKind.year, DateTime.utc(2026, 5, 9), yearMonth: 7),
          Span(DateTime.utc(2025, 7), DateTime.utc(2026, 6, 30)));
    });

    test('months close in order, and a running month never', () {
      expect(sampleBooks.months.map((BookMonth m) => m.state),
          <MonthState>[MonthState.now, MonthState.waiting, MonthState.ready]);
      final Books b = booksFromJson(bookJson(closed: '2026-10-31'));
      expect(b.monthToClose?.from, DateTime.utc(2026, 11));
    });
  });

  group('totals are those of the server and add up', () {
    test('profit and loss', () {
      expect(row(ReportId.profit, RowWord.gross).values, <double?>[6000, 5000]);
      expect(row(ReportId.profit, RowWord.profit).values, <double?>[2500, 2000]);
      expect(sampleStatements.change, 500);
    });

    test('what it has is what it owes and the share', () {
      expect(row(ReportId.balance, RowWord.owedAndShare).values, <double?>[12000.5, 9000]);
      expect(row(ReportId.balance, RowWord.totalHas).values, <double?>[12000.5, 9000]);
    });

    test('a statement that does not add up warns', () {
      expect(tableOf(ReportId.balance, sampleStatements).warn, isFalse);
      expect(row(ReportId.trial, RowWord.total).values, <double?>[0, 5000.5, 5000.5, 0]);
      expect(tableOf(ReportId.trial, sampleStatements).warn, isFalse);
      final Map<String, dynamic> j = jsonDecode(statementsJson) as Map<String, dynamic>;
      ((j['trialBalance'] as List<dynamic>).first as Map<String, dynamic>)['debit'] = 1;
      expect(tableOf(ReportId.trial, statementsFromJson(j)).warn, isTrue);
    });

    test('money is cash, bank, wallets and cards only', () {
      expect(sampleStatements.money.map((AccountLine x) => x.code), <String>['1010', '1020']);
      expect(sampleStatements.customersOwe, 1500);
    });

    test('a supplier account grows on the credit side', () {
      final LedgerRow r = ledgerRowFromJson(<String, dynamic>{
        'entry_id': 'e',
        'entry_no': 1,
        'entry_date': '2026-12-01',
        'debit': 0,
        'credit': '50.10',
        'balance': '-50.10',
      }, '2010');
      expect((r.amount, r.balance), (50.10, 50.10));
    });
  });

  group('the file for the accountant', () {
    test('eight sheets in the order of the website, in both languages', () {
      expect(AccountsSheets(en).forAccountant(data()).map((XlsxSheet s) => s.name), <String>[
        'Overview', 'Profit and loss', 'Balance sheet', 'Cash flow', //
        'Trial balance', 'VAT', 'Journal', 'Closing',
      ]);
      expect(AccountsSheets(ar).forAccountant(data()).map((XlsxSheet s) => s.name), <String>[
        'نظرة عامة', 'الأرباح والخسائر', 'الميزانية', 'التدفقات النقدية', //
        'ميزان المراجعة', 'ضريبة القيمة المضافة', 'دفتر اليومية', 'الإقفال',
      ]);
    });

    test('the journal is oldest first with real days, numbers and a total', () {
      final XlsxSheet j = AccountsSheets(en).journal(FakeAccounts().entries, sampleAccounts);
      expect(j.rows.first.take(3), <Object?>[1, DateTime.utc(2026, 12, 2), 'Invoice']);
      expect(j.rows.first.last, 'Raqimo');
      expect(j.rows[4].last, 'Test Person');
      expect(j.rows.last.sublist(6, 8), <Object?>[300.75, 300.75]);
      expect(j.strong, <int>{j.rows.length - 1});
    });

    test('numbers and days are real, words never become a formula, Arabic runs right to left', () {
      final List<Entry> entries = <Entry>[
        for (final (int i, String memo) in <String>['=1+1', '+2', '-3', '@SUM(A1)'].indexed)
          entryFromJson(entryJson(i + 1, memo: memo)),
      ];
      final Map<String, String> file = unzip(makeXlsx(AccountsSheets(ar).forAccountant(data(entries))));
      final String journal = file['xl/worksheets/sheet7.xml']!;
      expect(journal, isNot(contains('<f>')));
      expect(journal, allOf(contains('=1+1'), contains('@SUM(A1)'), contains('rightToLeft="1"')));
      expect(journal, contains('<v>100.25</v>'));
      // 2 December 2026 as Excel counts days.
      expect(journal, contains('<v>${DateTime.utc(2026, 12, 2).difference(DateTime.utc(1899, 12, 30)).inDays}</v>'));
      expect(file.keys.where((String k) => k.startsWith('xl/worksheets/')), hasLength(8));
      expect(unzip(makeXlsx(AccountsSheets(en).forAccountant(data())))['xl/worksheets/sheet7.xml'],
          isNot(contains('rightToLeft')));
    });

    test('a page that fails means no file', () async {
      final FakeAccounts repo = FakeAccounts()
        ..entries = <Entry>[for (int i = 1; i <= 450; i++) entryFromJson(entryJson(i))];
      final GetWholeJournal whole = GetWholeJournal(repo);
      expect((await whole(december)).toNullable(), hasLength(450));
      expect(repo.calls, <String>['journal 0 200', 'journal 200 200', 'journal 400 200']);

      repo.failsAt = 400;
      final ExportCubit cubit =
          ExportCubit(GetForAccountant(repo, whole), GetStatements(repo), whole, GetAccounts(repo));
      await cubit.forAccountant(sampleBooks, december, 'x', AccountsSheets(en).forAccountant);
      expect(cubit.state, isA<ExportFailed>());

      repo.failsAt = null;
      await cubit.forAccountant(sampleBooks, december, 'raqimo-accountant', AccountsSheets(en).forAccountant);
      final MadeFile made = (cubit.state as ExportDone).file;
      expect((made.name, made.parts), ('raqimo-accountant.xlsx', 8));
      await cubit.close();
    });

    test('stopping leaves no file behind', () async {
      final FakeAccounts repo = FakeAccounts();
      final GetWholeJournal whole = GetWholeJournal(repo);
      final ExportCubit cubit =
          ExportCubit(GetForAccountant(repo, whole), GetStatements(repo), whole, GetAccounts(repo));
      final Future<void> job = cubit.forAccountant(sampleBooks, december, 'x', AccountsSheets(en).forAccountant);
      cubit.cancel();
      await job;
      expect(cubit.state, isA<ExportIdle>());
      await cubit.close();
    });

    test('a saved copy is never sent to anyone', () async {
      final FakeAccounts repo = FakeAccounts()
        ..fails = const NetworkFailure()
        ..saved = (books: sampleBooks, statements: sampleStatements, at: DateTime(2026, 12, 19));
      final GetWholeJournal whole = GetWholeJournal(repo);
      final ExportCubit cubit =
          ExportCubit(GetForAccountant(repo, whole), GetStatements(repo), whole, GetAccounts(repo));
      await cubit.statements(sampleBooks, december, 'x', (Statements s) => <XlsxSheet>[AccountsSheets(en).overview(s)]);
      expect(cubit.state, isA<ExportFailed>());
      await cubit.close();
    });
  });

  test('offline the saved copy answers for its own days only', () async {
    final FakeAccounts repo = FakeAccounts()
      ..fails = const NetworkFailure()
      ..saved = (books: sampleBooks, statements: sampleStatements, at: DateTime(2026, 12, 19));
    final Either<Failure, StatementsAnswer> same = await GetStatements(repo)(sampleBooks, december);
    expect(same.toNullable()?.savedAt, DateTime(2026, 12, 19));
    final Span other = periodOf(PeriodKind.month, DateTime.utc(2026, 11));
    expect((await GetStatements(repo)(sampleBooks, other)).isLeft(), isTrue);
    repo.fails = const ServerFailure(code: 'books_off');
    expect((await GetStatements(repo)(sampleBooks, december)).isLeft(), isTrue, reason: 'a refusal is not offline');
  });

  testWidgets('one statement on A4 paper, over more pages when it is long', (WidgetTester tester) async {
    await tester.runAsync(() async {
      for (final (String lang, AppLocalizations l, ReportId id) in <(String, AppLocalizations, ReportId)>[
        ('en', en, ReportId.profit),
        ('ar', ar, ReportId.balance),
        ('ar', ar, ReportId.trial),
      ]) {
        setNumberLanguage(lang);
        final MadeFile f = await StatementPdf(l, business: lang == 'ar' ? 'محل تجريبي' : 'Sample shop', currency: 'EGP')
            .make(id, sampleStatements);
        expect(f.name, 'raqimo-${id.name}-2026-12-01-2026-12-31.pdf');
        expect(String.fromCharCodes(f.bytes.take(5)), '%PDF-');
        expect(f.parts, 1);
        out?.let(f, lang);
      }
      final Statements long = statementsFromJson(<String, dynamic>{
        ...jsonDecode(statementsJson) as Map<String, dynamic>,
        'trialBalance': <Map<String, dynamic>>[
          for (int i = 0; i < 80; i++)
            <String, dynamic>{
              'code': '$i',
              'name': <String, String>{'en': 'Account $i', 'ar': 'حساب $i'},
              'opening': 1, 'debit': 2, 'credit': 2, 'closing': 0, //
            },
        ],
      });
      final MadeFile f = await StatementPdf(en, business: 'Sample shop', currency: 'EGP').make(ReportId.trial, long);
      expect(f.parts, greaterThan(1));
      if (out != null) {
        for (final (String lang, AppLocalizations l) in <(String, AppLocalizations)>[('en', en), ('ar', ar)]) {
          setNumberLanguage(lang);
          File('${out.path}/accountant-$lang.xlsx').writeAsBytesSync(makeXlsx(AccountsSheets(l).forAccountant(data())));
        }
      }
    });
  });
}

extension on Directory {
  void let(MadeFile f, String lang) => File('$path/$lang-${f.name}').writeAsBytesSync(f.bytes);
}
