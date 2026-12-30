import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/expenses/data/datasources/budget_remote_data_source.dart';
import 'package:raqimo/features/expenses/domain/entities/budget.dart';
import 'package:raqimo/features/expenses/domain/entities/expense.dart';
import 'package:raqimo/features/expenses/domain/repositories/budget_repository.dart';
import 'package:raqimo/features/expenses/domain/usecases/budgets.dart';
import 'package:raqimo/features/expenses/presentation/cubit/budget_cubits.dart';
import 'package:raqimo/features/expenses/presentation/pages/budgets_page.dart';
import 'package:raqimo/features/expenses/presentation/widgets/budget_hint.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

/// As expense_budget_status() answers.
final MonthBudgets _month = monthBudgetsFromJson(<String, dynamic>{
  'month': '2026-12-01',
  'currency': 'EGP',
  'budgets': <dynamic>[
    <String, dynamic>{
      'id': 'all', 'category': null, 'amount': 10000, 'alertPct': 80, 'active': true, //
      'spent': 5000, 'remaining': 5000, 'pct': 50, 'forecast': 11200.5, 'status': 'on_track_to_exceed',
    },
    <String, dynamic>{
      'id': 'mk', 'category': 'Marketing', 'amount': 1000, 'alertPct': 80, 'active': true, //
      'spent': 700, 'remaining': 300, 'pct': 70, 'forecast': 900, 'status': 'ok',
    },
    <String, dynamic>{
      'id': 'sup', 'category': 'Supplies', 'amount': 500, 'alertPct': 80, 'active': true, //
      'spent': 620, 'remaining': -120, 'pct': 124, 'forecast': 900, 'status': 'exceeded',
    },
    <String, dynamic>{
      'id': 'off', 'category': 'Transport', 'amount': 100, 'alertPct': 80, 'active': false, //
      'spent': 90, 'remaining': 10, 'pct': 90, 'forecast': 90, 'status': 'warning',
    },
  ],
  'unbudgeted': <dynamic>[
    <String, dynamic>{'category': 'rent', 'spent': 3000},
  ],
});

class _Repo implements BudgetRepository {
  final List<(BudgetDraft, String?)> saved = <(BudgetDraft, String?)>[];
  final List<DateTime> asked = <DateTime>[];
  Failure? refuse;

  @override
  Future<Either<Failure, MonthBudgets>> month(DateTime month) async {
    asked.add(month);
    return right(_month);
  }

  @override
  Future<Either<Failure, Unit>> save(BudgetDraft draft, {String? id}) async {
    if (refuse != null) return left(refuse!);
    saved.add((draft, id));
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> remove(String id) async => right(unit);
}

class _Access extends Fake implements GetWorkspaceAccess {
  _Access({this.write = true});
  final bool write;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams _) async => right(WorkspaceAccess(
        role: write ? WorkRole.owner : WorkRole.viewer,
        businessName: 'Shop',
        modules: const <String>{'expenses'},
        writable: write ? const <String>{'expenses'} : const <String>{},
      ));
}

Expense _expense(double amount, String category, DateTime day) =>
    Expense(id: 'x', description: 'x', amount: amount, currency: 'EGP', spentAt: day, category: category);

List<(String, double, BudgetLeftLevel)> _after(String? category, double amount, {Expense? editing}) =>
    <(String, double, BudgetLeftLevel)>[
      for (final BudgetLeft b in budgetsAfter(_month, category: category, amount: amount, editing: editing))
        (b.budget.id, b.left, b.level),
    ];

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  tearDown(() => setNumberLanguage('en'));

  test('what is left counts the expense on the screen, in its category and in all spending', () {
    expect(_after('marketing ', 50), <(String, double, BudgetLeftLevel)>[
      ('all', 4950, BudgetLeftLevel.fine),
      ('mk', 250, BudgetLeftLevel.fine),
    ]);
    expect(_after('Marketing', 100).last, ('mk', 200.0, BudgetLeftLevel.near));
    expect(_after('Marketing', 301).last, ('mk', -1.0, BudgetLeftLevel.over));
    expect(_after('Transport', 5).map(((String, double, BudgetLeftLevel) r) => r.$1), <String>['all']);
    expect(_after(null, 5), hasLength(1));
  });

  test('an expense being changed is not counted twice', () {
    final Expense old = _expense(200, 'Marketing', DateTime(2026, 12, 5));
    expect(_after('Marketing', 200, editing: old).last, ('mk', 300.0, BudgetLeftLevel.fine));
    // Moved here from another category: only all spending had it.
    final Expense moved = _expense(200, 'Rent', DateTime(2026, 12, 5));
    expect(_after('Marketing', 200, editing: moved), <(String, double, BudgetLeftLevel)>[
      ('all', 5000, BudgetLeftLevel.fine),
      ('mk', 100, BudgetLeftLevel.near),
    ]);
    final Expense lastMonth = _expense(200, 'Marketing', DateTime(2026, 11, 5));
    expect(_after('Marketing', 200, editing: lastMonth).last.$2, 100);
  });

  test('the month is read once, again for another month', () async {
    final _Repo repo = _Repo();
    final BudgetHintCubit cubit = BudgetHintCubit(GetMonthBudgets(repo));
    addTearDown(cubit.close);
    await cubit.show(DateTime(2026, 12, 3));
    await cubit.show(DateTime(2026, 12, 28));
    await cubit.show(DateTime(2026, 11, 28));
    expect(repo.asked, <DateTime>[DateTime(2026, 12), DateTime(2026, 11)]);
  });

  testWidgets('a budget that is almost used shows before the expense is saved', (WidgetTester tester) async {
    phone(tester);
    final BudgetHintCubit cubit = BudgetHintCubit(GetMonthBudgets(_Repo()));
    addTearDown(cubit.close);
    await cubit.show(DateTime(2026, 12, 3));
    Widget hint(double amount) => screen(BlocProvider<BudgetHintCubit>.value(
        value: cubit, child: Scaffold(body: BudgetHint(category: 'Marketing', amount: amount))));
    await tester.pumpWidget(hint(10));
    expect(find.textContaining('Marketing: EGP'), findsOneWidget);
    await tester.pumpWidget(hint(150));
    await tester.pumpAndSettle();
    expect(find.textContaining('Marketing is almost used'), findsOneWidget);
    await tester.pumpWidget(hint(400));
    await tester.pumpAndSettle();
    expect(find.textContaining('goes over its budget'), findsOneWidget);
  });

  for (final (String lang, bool dark, double text) in <(String, bool, double)>[
    ('en', true, 1),
    ('ar', false, 1),
    ('ar', true, 1.6),
  ]) {
    testWidgets('budgets page, $lang $text', (WidgetTester tester) async {
      phone(tester, text > 1 ? const Size(340, 740) : const Size(402, 874));
      setNumberLanguage(lang);
      final _Repo repo = _Repo();
      final BudgetsCubit cubit = BudgetsCubit(_Access(), GetMonthBudgets(repo), ChangeBudget(repo));
      addTearDown(cubit.close);
      await cubit.load();
      await shootFrame(
          tester,
          'budgets_${lang}_$text',
          screen(BlocProvider<BudgetsCubit>.value(value: cubit, child: const BudgetsView()),
              lang: lang, dark: dark, text: text));
      final Finder add = find.byIcon(Icons.add_rounded);
      await tester.scrollUntilVisible(add, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'budget_form_${lang}_$text');
    });
  }

  testWidgets('a budget is changed without its category; a refusal keeps the form', (WidgetTester tester) async {
    phone(tester);
    final _Repo repo = _Repo()..refuse = const NetworkFailure();
    final BudgetsCubit cubit = BudgetsCubit(_Access(), GetMonthBudgets(repo), ChangeBudget(repo));
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(screen(BlocProvider<BudgetsCubit>.value(value: cubit, child: const BudgetsView())));
    await tester.tap(find.text('Marketing'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1500');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    repo.refuse = null;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.saved.single.$2, 'mk');
    expect(repo.saved.single.$1.amount, 1500);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('someone who only reads cannot change a budget', (WidgetTester tester) async {
    phone(tester);
    final _Repo repo = _Repo();
    final BudgetsCubit cubit = BudgetsCubit(_Access(write: false), GetMonthBudgets(repo), ChangeBudget(repo));
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(screen(BlocProvider<BudgetsCubit>.value(value: cubit, child: const BudgetsView())));
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    await tester.tap(find.text('Marketing'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
  });
}
