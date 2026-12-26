// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/crm/data/models/crm_models.dart';
import 'package:raqimo/features/crm/domain/entities/sales_overview.dart';
import 'package:raqimo/features/crm/domain/repositories/crm_repository.dart';
import 'package:raqimo/features/crm/domain/usecases/crm_usecases.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/repositories/home_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_home_summary.dart';
import 'package:raqimo/features/reports/presentation/cubit/report_extras_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/reports/domain/entities/decisions_report.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/domain/repositories/reports_repository.dart';
import 'package:raqimo/features/reports/domain/usecases/get_decisions.dart';
import 'package:raqimo/features/reports/domain/usecases/get_expenses_by_category.dart';
import 'package:raqimo/features/reports/domain/usecases/get_cash_flow.dart';
import 'package:raqimo/features/reports/domain/usecases/get_report_summary.dart';
import 'package:raqimo/features/reports/domain/usecases/get_top_customers.dart';
import 'package:raqimo/features/reports/domain/usecases/get_top_debtors.dart';
import 'package:raqimo/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:raqimo/features/reports/presentation/pages/reports_page.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

// ── Realistic data ────────────────────────────────────────────────────────────

const _summary = ReportSummary(
  revenue: 142500,
  expenses: 48300,
  netProfit: 61200,
  collectionRate: 78,
  collected: 111000,
  outstanding: 31500,
);

const _before = ReportSummary(
  revenue: 120000, expenses: 41200, netProfit: 44800, collectionRate: 70, collected: 86000, outstanding: 40000,
);

final _topCustomers = <TopCustomer>[
  const TopCustomer(
      customerId: 'c1',
      name: 'Al-Noor Medical Supplies & Equipment Ltd',
      total: 48000,
      outstanding: 12000),
  const TopCustomer(
      customerId: 'c2', name: 'Ahmed Mohamed Youssef', total: 32000),
  const TopCustomer(customerId: 'c3', name: 'Sara Mahmoud', total: 21500),
];

final _expenses = <ExpenseByCategory>[
  const ExpenseByCategory(category: 'Salaries', total: 22000),
  const ExpenseByCategory(category: 'Rent', total: 12000),
  const ExpenseByCategory(category: 'Supplies', total: 8300),
  const ExpenseByCategory(category: 'Utilities', total: 4200),
  const ExpenseByCategory(category: 'Other', total: 1800),
];

final _topDebtors = <TopDebtor>[
  const TopDebtor(
      customerId: 'c1',
      name: 'Al-Noor Medical Supplies & Equipment Ltd',
      outstanding: 12000,
      oldestOverdueDays: 45,
      overdueCount: 2),
  const TopDebtor(
      customerId: 'c4',
      name: 'Blue Sky Trading & Commerce',
      outstanding: 8500,
      oldestOverdueDays: 15,
      overdueCount: 1),
  const TopDebtor(
      customerId: 'c5',
      name: 'Youssef Construction LLC',
      outstanding: 7000,
      oldestOverdueDays: 72,
      overdueCount: 3),
];

const _decisions = DecisionsReport(
  currency: 'EGP',
  decisions: <Decision>[
    Decision(
      code: 'collect_overdue',
      severity: 'high',
      amount: 19500,
      amountMeans: LocalizedText('you can collect', 'يمكنك تحصيلها'),
      title:
          LocalizedText('Collect overdue invoices', 'تحصيل الفواتير المتأخرة'),
      why: LocalizedText('3 customers over 30 days late',
          '3 عملاء متأخرون أكثر من 30 يوم'),
      action: LocalizedText('See invoices', 'عرض الفواتير'),
      toSection: 'invoices',
    ),
  ],
  products: <DecisionProduct>[
    DecisionProduct(
      id: 'p1',
      name: 'Dental Implant Package',
      revenue: 42000,
      profit: 18500,
      marginPct: 44,
    ),
    DecisionProduct(
      id: 'p2',
      name: 'Orthodontic Treatment — Full Braces',
      revenue: 31000,
      profit: 9800,
      marginPct: 32,
    ),
    DecisionProduct(
      id: 'p3',
      name: 'Whitening Session',
      revenue: 12000,
      profit: 1400,
      marginPct: 12,
    ),
  ],
  previousCosts: <ExpenseByCategory>[],
);

// ── Fake repository ───────────────────────────────────────────────────────────

class _FakeRepo implements ReportsRepository {
  _FakeRepo({this.failDebtors = false});
  final bool failDebtors;

  @override
  Future<Either<Failure, ReportSummary>> getSummary(
          {required DateTime from, required DateTime to}) async =>
      right(from.isBefore(ReportsPeriod.month.range().from) ? _before : _summary);

  @override
  Future<Either<Failure, List<CashFlowPoint>>> getCashFlow({DateTime? from, DateTime? to}) async =>
      right(<CashFlowPoint>[
        for (final (int back, double moneyIn, double moneyOut) in const <(int, double, double)>[
          (4, 62000, 40000), (3, 81000, 38500), (2, 54000, 61000), (1, 86000, 41200), (0, 111000, 48300),
        ])
          CashFlowPoint(month: DateTime(to!.year, to.month - back), moneyIn: moneyIn, moneyOut: moneyOut, runningBalance: 0),
      ]);

  @override
  Future<Either<Failure, List<TopCustomer>>> getTopCustomers(
          {DateTime? from, DateTime? to}) async =>
      right(_topCustomers);

  @override
  Future<Either<Failure, List<ExpenseByCategory>>> getExpensesByCategory(
          {required DateTime from, required DateTime to}) async =>
      right(_expenses);

  @override
  Future<Either<Failure, List<TopDebtor>>> getTopDebtors(
          {int limit = 5}) async =>
      failDebtors
          ? left(const NetworkFailure())
          : right(_topDebtors);

  @override
  Future<Either<Failure, DecisionsReport>> getDecisions(
          {String period = 'month'}) async =>
      right(_decisions);

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

/// Every day of a month or 30 days; every month of a quarter or a year.
class _FakeHome implements HomeRepository {
  @override
  Future<Either<Failure, HomeSummary>> getSummary({String period = 'month', DateTime? from, DateTime? to}) async {
    final bool monthly = period == 'quarter' || period == 'ytd';
    return right(HomeSummary(
      netProfit: 62700, revenue: 142500, collected: 111000, expenses: 48300, outstanding: 31500, outstandingInvoiceCount: 4,
      collectedChangePct: 29, expensesChangePct: 17, netProfitChangePct: -8,
      trend: <TrendPoint>[
        for (int i = 0; i < (monthly ? 12 : 25); i++)
          TrendPoint(
            date: monthly ? DateTime(2026, i + 1) : DateTime(2026, 12, i + 1),
            income: monthly ? (i < 4 ? 0 : 9000.0 * (i % 4)) : (i % 5 == 0 ? 22200 : 0),
            expenses: monthly ? (i < 4 ? 0 : 14000.0 - 900 * i) : (i % 3 == 0 ? 5360 : 0),
          ),
      ],
    ));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeCrm implements CrmRepository {
  @override
  Future<Either<Failure, SalesOverview>> getOverview() async => right(salesOverviewFromJson(<String, dynamic>{
        'stages': <dynamic>[
          for (final (String s, int n, num v) in const <(String, int, num)>[
            ('new', 3, 40000), ('qualified', 2, 65000), ('proposal', 4, 120000), ('negotiation', 1, 30000), ('won', 2, 82000), ('lost', 1, 9000),
          ])
            <String, dynamic>{'stage': s, 'count': n, 'value': v},
        ],
        'sources': <dynamic>[
          <String, dynamic>{'source': 'walk_in', 'leads': 2, 'converted': 1, 'wonValue': 0},
          <String, dynamic>{'source': 'instagram', 'leads': 9, 'converted': 3, 'wonValue': '52000.00'},
          <String, dynamic>{'source': 'referral', 'leads': 5, 'converted': 2, 'wonValue': 30000},
        ],
        'pipeline': <String, dynamic>{'openCount': 10, 'closingThisMonth': 2},
      }));

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeWorkspace implements WorkspaceRepository {
  const _FakeWorkspace(this.modules);
  final Set<String> modules;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: WorkRole.owner, businessName: 'Demo', modules: modules, writable: const <String>{'invoices', 'expenses', 'customers'}));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

ReportsCubit _makeCubit({bool failDebtors = false}) {
  final _FakeRepo r = _FakeRepo(failDebtors: failDebtors);
  return ReportsCubit(
    GetReportSummary(r),
    GetCashFlow(r),
    GetTopCustomers(r),
    GetExpensesByCategory(r),
    GetTopDebtors(r),
    GetDecisions(r),
    GetHomeSummary(_FakeHome()),
    currencyProvider: () => 'EGP',
  );
}

// ── Pump and save helpers ─────────────────────────────────────────────────────

Future<void> _pump(
  WidgetTester tester, {
  required ReportsCubit cubit,
  ThemeMode mode = ThemeMode.dark,
  Locale locale = const Locale('en'),
  double text = 1,
  Set<String> modules = const <String>{'crm', 'ai'},
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final ReportExtrasCubit extras = ReportExtrasCubit(GetSalesOverview(_FakeCrm()), GetWorkspaceAccess(_FakeWorkspace(modules)));
  addTearDown(extras.close);
  await extras.load();
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2
    ..padding = const FakeViewPadding(top: 100, bottom: 68)
    ..viewPadding = const FakeViewPadding(top: 100, bottom: 68);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: ReportsPage.buildForTest(cubit: cubit, extras: extras),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await box.toImage(pixelRatio: 2);
    final ByteData? png =
        await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    print('Saved: $dir/$name.png');
  });
}

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(File(f)
          .readAsBytes()
          .then((List<int> b) => ByteData.sublistView(b as Uint8List)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load('Plus Jakarta Sans',
      w.map((String x) => 'assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo', w.map((String x) => 'assets/fonts/Cairo-$x.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('reports loaded — dark EN (top)', (WidgetTester tester) async {
    final ReportsCubit cubit = _makeCubit();
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester,
        cubit: cubit, mode: ThemeMode.dark, locale: const Locale('en'));
    await _save(tester, 'reports_dark_en_top');
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('reports loaded — light AR (top)', (WidgetTester tester) async {
    final ReportsCubit cubit = _makeCubit();
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester,
        cubit: cubit, mode: ThemeMode.light, locale: const Locale('ar'));
    await _save(tester, 'reports_light_ar_top');
    expect(find.byType(Scaffold), findsOneWidget);
  });

  Future<ReportsCubit> loaded({bool failDebtors = false}) async {
    final ReportsCubit cubit = _makeCubit(failDebtors: failDebtors);
    addTearDown(cubit.close);
    await cubit.load();
    return cubit;
  }

  Future<void> scrollTo(WidgetTester tester, String text) async {
    await Scrollable.ensureVisible(tester.element(find.text(text)));
    await tester.pumpAndSettle();
  }

  testWidgets('charts come first; sales charts above month by month', (WidgetTester tester) async {
    await _pump(tester, cubit: await loaded());
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Your money') < y('Pipeline by stage'), isTrue);
    expect(y('Where your buyers come from') < y('Month by month'), isTrue);
    expect(find.text('29% more than before'), findsOneWidget);
    expect(find.text('8% less than before'), findsOneWidget);
    expect(find.text('Business review'), findsNothing);
    await scrollTo(tester, 'Pipeline by stage');
    await _save(tester, 'reports_sales_dark');
    await scrollTo(tester, 'Month by month');
    await _save(tester, 'reports_dark_en_scrolled');
  });

  testWidgets('a year is drawn month by month', (WidgetTester tester) async {
    final ReportsCubit cubit = await loaded();
    await _pump(tester, cubit: cubit);
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.text('Cash left so far'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byType(RqChart).first));
    await tester.pumpAndSettle();
    await _save(tester, 'reports_year_dark');
  });

  testWidgets('notes and actions have no chart', (WidgetTester tester) async {
    await _pump(tester, cubit: await loaded(), mode: ThemeMode.light);
    await tester.tap(find.text('Notes & actions'));
    await tester.pumpAndSettle();
    expect(find.byType(RqChart), findsNothing);
    expect(find.byType(RqDonut), findsNothing);
    expect(find.text('Ask Raqimo AI'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    await _save(tester, 'reports_notes_light');
  });

  testWidgets('a business without deals has no sales charts', (WidgetTester tester) async {
    await _pump(tester, cubit: await loaded(), modules: const <String>{});
    expect(find.text('Pipeline by stage'), findsNothing);
    expect(find.text('Month by month'), findsOneWidget);
  });

  testWidgets('large Arabic text fits both parts; a failed card says so', (WidgetTester tester) async {
    await _pump(tester, cubit: await loaded(failDebtors: true), locale: const Locale('ar'), text: 1.5);
    await tester.tap(find.byIcon(Icons.checklist_rounded));
    await tester.pumpAndSettle();
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
