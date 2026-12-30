import 'package:raqimo/features/expenses/presentation/widgets/expense_labels.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/expenses/domain/entities/budget.dart';
import 'package:raqimo/features/expenses/domain/entities/expense.dart';
import 'package:raqimo/features/expenses/domain/repositories/budget_repository.dart';
import 'package:raqimo/features/expenses/domain/usecases/budgets.dart';
import 'package:raqimo/features/expenses/presentation/cubit/budget_cubits.dart';
import 'package:raqimo/features/expenses/domain/entities/fixed_costs.dart';
import 'package:raqimo/features/expenses/domain/entities/receipt_draft.dart';
import 'package:raqimo/features/expenses/domain/expenses_csv.dart';
import 'package:raqimo/features/expenses/domain/repositories/fixed_costs_repository.dart';
import 'package:raqimo/features/expenses/domain/usecases/fixed_costs.dart';
import 'package:raqimo/features/expenses/domain/usecases/update_expense.dart';
import 'package:raqimo/features/expenses/data/models/fixed_costs_models.dart';
import 'package:raqimo/features/expenses/presentation/cubit/fixed_costs_cubits.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/expenses/domain/repositories/expense_repository.dart';
import 'package:raqimo/features/expenses/domain/usecases/create_expense.dart';
import 'package:raqimo/features/expenses/domain/usecases/delete_expense.dart';
import 'package:raqimo/features/expenses/domain/usecases/get_expenses.dart';
import 'package:raqimo/features/expenses/domain/usecases/receipts.dart';
import 'package:raqimo/features/expenses/presentation/cubit/create_expense_cubit.dart';
import 'package:raqimo/features/expenses/presentation/cubit/create_expense_state.dart';
import 'package:raqimo/features/expenses/presentation/cubit/expenses_cubit.dart';
import 'package:raqimo/features/expenses/presentation/cubit/expenses_state.dart';
import 'package:raqimo/features/expenses/presentation/pages/create_expense_page.dart';
import 'package:raqimo/features/expenses/presentation/pages/expenses_page.dart';
import 'package:raqimo/core/widgets/photo_view_page.dart';
import 'package:raqimo/features/expenses/presentation/widgets/receipt_picker.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

/// One grey pixel.
final ReceiptFile _photo = ReceiptFile(
    bytes: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mOor6//DwAFhAKAjM1mJgAAAABJRU5ErkJggg=='),
    contentType: 'image/png');

Expense _e(String id, double amount, DateTime at, {String category = 'Rent', bool receipt = false}) => Expense(
    id: id,
    description: 'Expense $id',
    amount: amount,
    currency: 'EGP',
    spentAt: at,
    category: category,
    hasReceipt: receipt);

class _Repo implements ExpenseRepository {
  List<Expense> all = <Expense>[
    _e('old', 900, DateTime(2026, 11, 3), category: 'Couriers'),
    _e('b', 250, DateTime(2026, 12, 20), receipt: true),
    _e('a', 100, DateTime(2026, 12, 2)),
  ];
  Either<Failure, ReceiptDraft> read = right(
      ReceiptDraft(amount: 142.5, spentAt: DateTime(2026, 12, 24), category: 'transport', description: 'Fuel station'));
  Failure? listFails, attachFails, createFails;
  final List<String> attached = <String>[];
  ({double amount, String? category, String description, DateTime spentAt})? created;

  @override
  Future<Either<Failure, List<Expense>>> getExpenses({String? category, int? limit}) async =>
      listFails == null ? right(all) : left(listFails!);
  @override
  Future<Either<Failure, Unit>> deleteExpense(String id) async {
    all = <Expense>[
      for (final Expense e in all)
        if (e.id != id) e
    ];
    return right(unit);
  }

  @override
  Future<Either<Failure, Expense>> createExpense(
      {required String description,
      required double amount,
      String? currency,
      required DateTime spentAt,
      String? category,
      String? receiptUrl}) async {
    if (createFails case final Failure f) return left(f);
    created = (amount: amount, category: category, description: description, spentAt: spentAt);
    return right(_e('new', amount, spentAt));
  }

  ({String id, double? amount, String? category})? updated;
  @override
  Future<Either<Failure, Expense>> updateExpense(
      {required String id,
      String? description,
      double? amount,
      DateTime? spentAt,
      String? category,
      String? receiptUrl}) async {
    updated = (id: id, amount: amount, category: category);
    return right(_e(id, amount!, spentAt!));
  }

  @override
  Future<Either<Failure, ReceiptDraft>> scanReceipt(List<int> bytes, String contentType) async => read;
  @override
  Future<Either<Failure, Unit>> attachReceipt(String expenseId, List<int> bytes, String contentType) async {
    if (attachFails case final Failure f) return left(f);
    attached.add(expenseId);
    all = <Expense>[for (final Expense e in all) e.id == expenseId ? _e(e.id, e.amount, e.spentAt, receipt: true) : e];
    return right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Workspace implements WorkspaceRepository {
  WorkRole role = WorkRole.owner;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: role,
      businessName: 'Sample',
      modules: const <String>{'expenses'},
      writable: <String>{if (role != WorkRole.viewer) 'expenses'}));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Fixed implements FixedCostsRepository {
  List<RegularCost> costs = <RegularCost>[
    RegularCost(
        id: 'rent',
        name: 'Warehouse rent',
        category: 'Rent',
        amount: 20000,
        frequency: CostFrequency.monthly,
        start: DateTime(2026, 9),
        next: DateTime(2027),
        remindDays: 3,
        status: CostStatus.active,
        recorded: 4),
    RegularCost(
        id: 'net',
        name: 'Internet',
        category: 'Utilities',
        amount: 900,
        frequency: CostFrequency.quarterly,
        start: DateTime(2027, 2),
        next: DateTime(2027, 2),
        remindDays: 0,
        status: CostStatus.paused,
        recorded: 0),
  ];
  bool paid = false;
  int payrollReads = 0;
  Failure? fails;
  ({RegularCostDraft draft, String? id})? saved;
  ({String id, bool paused})? pausedCall;
  String? deleted;
  List<PayLine>? lines;

  @override
  Future<Either<Failure, RegularCosts>> getCosts() async => right(RegularCosts(costs, 20000));
  @override
  Future<Either<Failure, Unit>> saveCost(RegularCostDraft draft, {String? id}) async {
    if (fails case final Failure f) return left(f);
    saved = (draft: draft, id: id);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setPaused(String id, {required bool paused}) async {
    pausedCall = (id: id, paused: paused);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteCost(String id) async {
    deleted = id;
    return right(unit);
  }

  @override
  Future<Either<Failure, MonthPayroll>> getPayroll(DateTime month) async {
    payrollReads++;
    final DateTime? at = paid ? DateTime(2026, 12, 25) : null;
    return right(MonthPayroll(<PayrollLine>[
      PayrollLine(employeeId: '1', name: 'Mona', job: 'Cashier', salary: 9000, net: paid ? 8500 : null, paidAt: at),
      PayrollLine(employeeId: '2', name: 'Omar', job: 'Courier', salary: 8000, net: paid ? 8000 : null, paidAt: at),
      const PayrollLine(employeeId: '3', name: 'Sara'),
    ]));
  }

  @override
  Future<Either<Failure, Unit>> payMonth(DateTime month,
      {required DateTime paidAt, required List<PayLine> lines}) async {
    this.lines = lines;
    paid = true;
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> undoMonth(DateTime month) async {
    paid = false;
    return right(unit);
  }
}

Future<void> _pump(WidgetTester tester, Widget page,
    {ThemeMode mode = ThemeMode.dark, String lang = 'en', double text = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final ui.Image image =
        await (_shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(File(f).readAsBytes().then((List<int> b) => ByteData.sublistView(b as Uint8List)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load('Plus Jakarta Sans', w.map((String x) => 'assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo', w.map((String x) => 'assets/fonts/Cairo-$x.ttf'));
  if (Platform.environment['ICON_FONT'] case final String icons) await load('MaterialIcons', <String>[icons]);
}

class _NoBudgets extends Fake implements BudgetRepository {
  @override
  Future<Either<Failure, MonthBudgets>> month(DateTime month) async => left(const NetworkFailure());
}

void main() {
  test('Subscription has an Arabic name (#51)', () {
    expect(expenseCategoryLabel(lookupAppLocalizations(const Locale('ar')), 'Subscription'), 'اشتراك');
  });

  late _Repo repo;
  late _Fixed fixed;
  final _Workspace workspace = _Workspace();
  setUpAll(_loadFonts);
  setUp(() async {
    repo = _Repo();
    fixed = _Fixed();
    workspace.role = WorkRole.owner;
    await GetIt.instance.reset();
    GetIt.instance.registerFactory(
        () => CreateExpenseCubit(CreateExpense(repo), ScanReceipt(repo), AttachReceipt(repo), UpdateExpense(repo)));
    // No budgets here: the form works without them (see budgets_test.dart).
    GetIt.instance.registerFactory(() => BudgetHintCubit(GetMonthBudgets(_NoBudgets())));
  });
  tearDownAll(GetIt.instance.reset);

  ExpensesCubit cubit() => ExpensesCubit(
      GetExpenses(repo), DeleteExpense(repo), GetReceiptUrl(repo), AttachReceipt(repo), GetWorkspaceAccess(workspace));
  Finder t(String s) => find.textContaining(s);
  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<ExpensesCubit> openList(WidgetTester tester, {ThemeMode mode = ThemeMode.dark, String lang = 'en'}) async {
    final ExpensesCubit c = cubit();
    unawaited(c.load());
    addTearDown(c.close);
    await _pump(
        tester,
        MultiBlocProvider(providers: <BlocProvider<dynamic>>[
          BlocProvider<ExpensesCubit>.value(value: c),
          BlocProvider<RegularCostsCubit>(
              create: (_) => RegularCostsCubit(GetRegularCosts(fixed), ChangeRegularCost(fixed))..load()),
          BlocProvider<SalariesCubit>(create: (_) => SalariesCubit(GetPayroll(fixed), RecordPayroll(fixed))),
        ], child: ExpensesView(currency: 'EGP', pick: (_) async => _photo)),
        mode: mode,
        lang: lang);
    return c;
  }

  test('a failed refresh keeps the list; a failed first load says why', () async {
    final ExpensesCubit c = cubit();
    repo.listFails = const NetworkFailure();
    await c.load();
    expect((c.state as ExpensesFailed).failure, isA<NetworkFailure>());
    repo.listFails = null;
    await c.load();
    repo.listFails = const NetworkFailure();
    await c.load(quiet: true);
    final ExpensesLoaded s = c.state as ExpensesLoaded;
    expect(s.expenses.map((Expense e) => e.id), <String>['b', 'a', 'old']);
    expect(s.totalOf(DateTime(2026, 12)), 350);
    await c.close();
  });

  test('a photo that cannot be read still goes with the expense', () async {
    repo.read = left(const NetworkFailure());
    final CreateExpenseCubit c = GetIt.instance();
    await c.useReceipt(_photo);
    expect(c.state.reading, ReceiptReading.unreadable);
    c
      ..setDescription('Fuel')
      ..setAmount(50);
    repo.createFails = const NetworkFailure();
    await c.submit();
    expect(c.state.failure, isA<NetworkFailure>());
    expect(c.state.savedWithReceipt, isNull);
    repo.createFails = null;
    await c.submit();
    expect(c.state.savedWithReceipt, isTrue);
    await c.submit(); // already saved: never twice
    expect(repo.attached, hasLength(1));
    await c.close();
  });

  testWidgets('photograph, check, save', (WidgetTester tester) async {
    bool? result;
    await _pump(
        tester,
        Scaffold(
            body: Builder(
                builder: (BuildContext context) => TextButton(
                    onPressed: () async => result = await Navigator.of(context).push<bool>(
                        MaterialPageRoute<bool>(builder: (_) => CreateExpensePage(pick: (_) async => _photo))),
                    child: const Text('go')))));
    await tap(tester, find.text('go'));
    await _save(tester, 'expense_new_dark_en');
    await tap(tester, find.text('Photograph the receipt'));
    expect(find.text('142.50'), findsOneWidget);
    expect(find.text('Fuel station'), findsOneWidget);
    expect(t('We read the receipt'), findsOneWidget);
    await _save(tester, 'expense_read_dark_en');
    await tester.tap(find.byType(Image).first);
    // The photo never decodes here, so its spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PhotoViewPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(PhotoViewPage))).pop();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, '١٥٠');
    repo.attachFails = const NetworkFailure();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save expense').last);
    expect((repo.created!.amount, repo.created!.category, repo.created!.spentAt),
        (150, 'Transport', DateTime(2026, 12, 24)));
    expect(result, isTrue);
    expect(t('the receipt did not upload'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('add a receipt to an old expense, then delete it', (WidgetTester tester) async {
    await openList(tester, mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'expenses_light_ar');
    expect(t('Couriers'), findsWidgets); // a category the app does not know
    await tap(tester, t('Expense old'));
    await _save(tester, 'expense_sheet_light_ar');
    await tap(tester, find.text('أضف إيصالًا'));
    expect(repo.attached, <String>['old']);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    await tap(tester, t('Expense old'));
    expect(find.text('عرض الإيصال'), findsOneWidget);
    await tap(tester, find.text('حذف'));
    await tap(tester, find.text('حذف').last);
    expect(repo.all.map((Expense e) => e.id), isNot(contains('old')));
  });

  testWidgets('the camera or photos sheet opens', (WidgetTester tester) async {
    await _pump(tester,
        Builder(builder: (BuildContext c) => TextButton(onPressed: () => pickReceipt(c), child: const Text('go'))));
    await tap(tester, find.text('go'));
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from photos'), findsOneWidget);
  });

  testWidgets('large text fits', (WidgetTester tester) async {
    await _pump(tester, CreateExpensePage(pick: (_) async => _photo), text: 1.5);
    await tap(tester, find.text('Photograph the receipt'));
    expect(tester.takeException(), isNull);
  });

  test('reads the costs and payroll the server sends', () {
    final RegularCosts c = regularCostsFromJson(<String, dynamic>{
      'items': <dynamic>[
        <String, dynamic>{
          'id': 'a',
          'name': 'Rent',
          'category': 'Rent',
          'amount': '20000.00',
          'frequency': 'weekly',
          'start_date': '2026-09-01',
          'next_run_date': '2027-01-01',
          'remind_days': 3,
          'status': 'paused',
          'occurrences': 4
        },
      ],
      'monthlyTotal': 0,
    });
    expect((c.items.single.amount, c.items.single.frequency, c.items.single.status, c.items.single.recorded),
        (20000, CostFrequency.weekly, CostStatus.paused, 4));
    final PayrollLine p = payrollLineFromJson(<String, dynamic>{
      'employeeId': '1',
      'fullName': 'Mona',
      'jobTitle': null,
      'baseSalary': 9000,
      'gross': null,
      'deductions': null,
      'net': null,
      'paidAt': null,
      'payslipId': null
    });
    expect((p.amount, p.isPaid), (9000, false));
  });

  test('the table for Excel cannot run a formula', () {
    final String csv = expensesCsv(<Expense>[
      Expense(
          id: '1',
          description: '=HYPERLINK("x")',
          amount: 5,
          currency: 'EGP',
          spentAt: DateTime(2026, 12, 2),
          category: 'Rent'),
    ]);
    expect(csv.split('\r\n').last, '2026-12-02,"\'=HYPERLINK(""x"")","Rent",5.00,EGP');
  });

  testWidgets('search and category filter; the total is of what is shown', (WidgetTester tester) async {
    final ExpensesCubit c = await openList(tester);
    await _save(tester, 'expenses_dark_en');
    await tap(tester, find.text('Rent').first);
    expect(t('Total shown'), findsOneWidget);
    expect(t('350'), findsWidgets);
    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No expense matches'), findsOneWidget);
    await c.load(quiet: true); // news from the server keeps the filter
    expect((c.state as ExpensesLoaded).category, 'Rent');
  });

  testWidgets('edit an expense', (WidgetTester tester) async {
    await openList(tester);
    await tap(tester, t('Expense a'));
    await tap(tester, find.text('Edit expense'));
    expect(find.text('Photograph the receipt'), findsNothing);
    await tester.enterText(find.byType(EditableText).first, '120');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save expense'));
    expect(repo.updated, (id: 'a', amount: 120, category: 'Rent'));
    expect(repo.created, isNull);
  });

  testWidgets('regular costs: a started one keeps its dates, a new one is added, a failure keeps the form',
      (WidgetTester tester) async {
    await openList(tester);
    await tap(tester, find.text('Regular costs'));
    await _save(tester, 'costs_dark_en');
    await tap(tester, t('Warehouse rent'));
    expect(find.text('First payment'), findsNothing);
    await tester.enterText(find.byType(EditableText).at(1), '21000');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect((fixed.saved!.id, fixed.saved!.draft.amount, fixed.saved!.draft.start), ('rent', 21000, null));
    await tap(tester, t('Internet'));
    await tap(tester, find.text('Resume'));
    expect(fixed.pausedCall, (id: 'net', paused: false));

    await tap(tester, find.byTooltip('Add a regular cost'));
    await tester.enterText(find.byType(EditableText).first, 'Electricity');
    await tester.enterText(find.byType(EditableText).at(1), '6500');
    await tester.pumpAndSettle();
    await _save(tester, 'cost_form_dark_en');
    fixed.fails = const NetworkFailure();
    await tap(tester, find.text('Save'));
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    fixed.fails = null;
    await tap(tester, find.text('Save'));
    expect((fixed.saved!.id, fixed.saved!.draft.name, fixed.saved!.draft.frequency),
        (null, 'Electricity', CostFrequency.monthly));
    await tap(tester, t('Internet'));
    await tap(tester, find.text('Delete'));
    await tap(tester, find.text('Delete').last);
    expect(fixed.deleted, 'net');
  });

  testWidgets('salaries: check, record, undo', (WidgetTester tester) async {
    await openList(tester, mode: ThemeMode.light, lang: 'ar');
    await tap(tester, find.text('الرواتب').first);
    await _save(tester, 'salaries_light_ar');
    await tap(tester, find.text('تسجيل الرواتب كمدفوعة'));
    await tester.enterText(find.byType(EditableText).at(2), '9500');
    await tester.pumpAndSettle();
    expect(find.text('الخصومات لا يمكن أن تزيد عن الراتب.'), findsOneWidget);
    await tap(tester, t('تسجيل الرواتب كمدفوعة'));
    expect(fixed.lines, isNull);
    await tester.enterText(find.byType(EditableText).at(2), '500');
    await tester.pumpAndSettle();
    expect(t('16,500'), findsOneWidget);
    await _save(tester, 'pay_light_ar');
    await tap(tester, t('تسجيل الرواتب كمدفوعة'));
    // Sara has no salary: she is left out.
    expect(fixed.lines,
        <PayLine>[(employeeId: '1', gross: 9000, deductions: 500), (employeeId: '2', gross: 8000, deductions: 0)]);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    await tap(tester, find.text('تراجع عن هذا الشهر'));
    await tap(tester, find.text('تراجع عن هذا الشهر').last);
    expect(fixed.paid, isFalse);
  });

  testWidgets('a viewer reads without buttons, and salaries are never asked for', (WidgetTester tester) async {
    workspace.role = WorkRole.viewer;
    await openList(tester);
    expect(find.text('Salaries'), findsNothing);
    expect(fixed.payrollReads, 0);
    expect(find.byTooltip('Record expense'), findsNothing);
    await tap(tester, t('Expense a'));
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Add a receipt'), findsNothing);
  });
}
