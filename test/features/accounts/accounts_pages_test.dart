import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/accounts/accounts_di.dart';
import 'package:raqimo/features/accounts/data/accounts_models.dart';
import 'package:raqimo/features/accounts/domain/accounts.dart';
import 'package:raqimo/features/accounts/domain/accounts_repository.dart';
import 'package:raqimo/features/accounts/presentation/pages/accounts_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';
import 'accounts_fixture.dart';

class _Workspace implements WorkspaceRepository {
  WorkRole role = WorkRole.owner;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: role, businessName: 'Sample shop', modules: const <String>{'crm'}, writable: const <String>{'crm'}));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(businessId: 'b', businessName: 'Sample', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void main() {
  final GetIt g = GetIt.instance;
  late FakeAccounts repo;
  late _Workspace workspace;
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() async {
    await g.reset();
    repo = FakeAccounts();
    workspace = _Workspace();
    g
      ..registerSingleton<AccountsRepository>(repo)
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(GetWorkspaceAccess(workspace));
    registerAccountsUseCases(g);
  });
  tearDown(() => setNumberLanguage('en'));
  tearDownAll(g.reset);

  Future<void> open(WidgetTester tester, {Size size = const Size(402, 1700)}) async {
    phone(tester, size);
    await tester.pumpWidget(screen(const AccountsPage()));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('the overview says what was earned, against the month before', (WidgetTester tester) async {
    await open(tester);
    expect(repo.calls, contains('statements 2026-12-01 2026-12-31'));
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.textContaining('2,500'), findsWidgets);
    expect(find.textContaining('500'), findsWidgets);
    expect(find.textContaining('10,500.50'), findsOneWidget);
    // Money out always carries a minus, not only a colour.
    expect(find.textContaining('-EGP 3,500'), findsOneWidget);
    expect(find.textContaining('-EGP 4,000'), findsOneWidget);
  });

  testWidgets('a number opens its movements, the entry and then its document', (WidgetTester tester) async {
    phone(tester, const Size(402, 1700));
    final GoRouter router = GoRouter(routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, __) => const AccountsPage()),
      GoRoute(path: '/invoice/:id', builder: (_, GoRouterState s) => Text('invoice ${s.pathParameters['id']}')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(routedScreen(router));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Customers owe you'));
    expect(repo.calls, contains('ledger 1100'));
    await tap(tester, find.textContaining('Bought tape'));
    expect(find.textContaining('Test Person'), findsOneWidget);
    await tap(tester, find.widgetWithText(RqButton, 'See the expense'));
    expect(find.textContaining('Bought tape'), findsWidgets);
    expect(find.textContaining('100.25'), findsWidgets);
  });

  testWidgets('an entry from an invoice opens that invoice', (WidgetTester tester) async {
    phone(tester, const Size(402, 1700));
    final GoRouter router = GoRouter(routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, __) => const AccountsPage()),
      GoRoute(path: '/invoice/:id', builder: (_, GoRouterState s) => Text('invoice ${s.pathParameters['id']}')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(routedScreen(router));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Journal'));
    await tap(tester, find.textContaining('INV-2'));
    await tap(tester, find.widgetWithText(RqButton, 'Open the invoice'));
    expect(find.text('invoice s2'), findsOneWidget);
  });

  testWidgets('the four reports are one swipe apart', (WidgetTester tester) async {
    await open(tester);
    await tap(tester, find.text('Reports'));
    expect(find.text('Profit before expenses'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('Capital'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a search reads the whole period before it says there is nothing', (WidgetTester tester) async {
    repo.entries = <Entry>[
      for (int i = 120; i >= 1; i--) entryFromJson(entryJson(i, memo: i == 1 ? 'Old tape' : null)),
    ];
    await open(tester);
    await tap(tester, find.text('Journal'));
    await tester.enterText(find.byType(TextField), 'tape');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Old tape'), findsOneWidget);
    expect(repo.calls, contains('journal 0 200'));
  });

  group('closing', () {
    testWidgets('a month closes only after a yes', (WidgetTester tester) async {
      await open(tester);
      await tap(tester, find.text('Closing'));
      expect(repo.calls, contains('checks 2026-10-31'));
      final Finder button = find.widgetWithText(RqButton, 'Close October 2026');
      await tap(tester, button);
      expect(find.text('Close October 2026?'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(repo.calls.where((String c) => c.startsWith('close')), isEmpty);
      await tap(tester, button);
      await tap(tester, find.text('Close October 2026').last);
      expect(repo.calls.where((String c) => c.startsWith('close')), <String>['close 2026-10-01']);
      expect(find.widgetWithText(RqButton, 'Close November 2026'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('books with a problem cannot be closed', (WidgetTester tester) async {
      repo.checks = checksFromJson(const <String, dynamic>{'balanced': true, 'problems': 1});
      await open(tester);
      await tap(tester, find.text('Closing'));
      expect(tester.widget<RqButton>(find.widgetWithText(RqButton, 'Close October 2026')).onPressed, isNull);
    });

    testWidgets('only the owner opens a month again, and says why', (WidgetTester tester) async {
      repo.books = booksFromJson(bookJson(closed: '2026-10-31'));
      workspace.role = WorkRole.accountant;
      await open(tester);
      await tap(tester, find.text('Closing'));
      expect(find.byIcon(Icons.lock_open_rounded), findsNothing);
      await tester.pumpWidget(const SizedBox());

      workspace.role = WorkRole.owner;
      await open(tester);
      await tap(tester, find.text('Closing'));
      await tap(tester, find.byIcon(Icons.lock_open_rounded));
      final Finder go = find.byType(RqButton);
      await tester.enterText(find.byType(TextField), 'no');
      await tester.pump();
      expect(tester.widget<RqButton>(go.last).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Wrong bill');
      await tester.pump();
      await tap(tester, go.last);
      expect(repo.calls.last, isNot(startsWith('close')));
      expect(repo.calls, contains('reopen 2026-10-01 Wrong bill'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  testWidgets('sales staff do not see the books', (WidgetTester tester) async {
    workspace.role = WorkRole.sales;
    await open(tester);
    expect(repo.calls, isEmpty);
    expect(find.textContaining('2,500'), findsNothing);
  });

  testWidgets('books that are off are explained and never start by themselves', (WidgetTester tester) async {
    repo.books = const Books(on: false);
    await open(tester);
    expect(repo.calls, isEmpty);
    await tap(tester, find.byType(RqButton));
    expect(repo.calls.first, 'start');
    expect(find.text('December 2026'), findsOneWidget);
  });

  testWidgets('offline the copy on the phone shows its time', (WidgetTester tester) async {
    repo
      ..fails = const NetworkFailure()
      ..saved = (books: sampleBooks, statements: sampleStatements, at: DateTime(2026, 12, 19, 9));
    await open(tester);
    expect(find.byType(RqOfflineBanner), findsOneWidget);
    expect(find.textContaining('10,500.50'), findsOneWidget);
  });

  testWidgets('small phone and large text do not overflow', (WidgetTester tester) async {
    phone(tester, const Size(320, 640));
    for (final String lang in <String>['en', 'ar']) {
      setNumberLanguage(lang);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(screen(const AccountsPage(), lang: lang, text: 2));
      await tester.pumpAndSettle();
      final RqTabs tabs = tester.widget<RqTabs>(find.byType(RqTabs));
      for (int i = 0; i < 4; i++) {
        tabs.onChanged(i);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$lang tab $i');
      }
    }
  });

  testWidgets('pictures', (WidgetTester tester) async {
    for (final (String lang, bool dark, double text) in <(String, bool, double)>[
      ('en', true, 1),
      ('ar', false, 1),
      ('ar', true, 1.6),
    ]) {
      setNumberLanguage(lang);
      phone(tester, const Size(402, 1150));
      await tester.pumpWidget(const SizedBox());
      await shootFrame(tester, 'x', screen(const AccountsPage(), lang: lang, dark: dark, text: text));
      await tester.pumpAndSettle();
      final RqTabs tabs = tester.widget<RqTabs>(find.byType(RqTabs));
      final String name = '$lang${dark ? '-dark' : ''}${text > 1 ? '-large' : ''}';
      for (int i = 0; i < 4; i++) {
        tabs.onChanged(i);
        await tester.pumpAndSettle();
        await saveShot(tester, '$name-$i');
      }
    }
  }, skip: Platform.environment['SCREENS_DIR'] == null);
}
