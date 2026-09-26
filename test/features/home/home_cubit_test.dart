import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/expenses/domain/entities/expense.dart';
import 'package:raqimo/features/expenses/domain/repositories/expense_repository.dart';
import 'package:raqimo/features/home/domain/entities/account_readiness.dart';
import 'package:raqimo/features/home/domain/entities/home_change.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/entities/smart_tip.dart';
import 'package:raqimo/features/home/domain/repositories/account_health_repository.dart';
import 'package:raqimo/features/home/domain/repositories/home_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_account_readiness.dart';
import 'package:raqimo/features/home/domain/usecases/get_home_summary.dart';
import 'package:raqimo/features/home/domain/usecases/get_smart_tips.dart';
import 'package:raqimo/features/home/presentation/cubit/home_cubit.dart';
import 'package:raqimo/features/home/presentation/cubit/home_state.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/domain/repositories/reports_repository.dart';
import 'package:raqimo/features/reports/domain/usecases/get_cash_flow_forecast.dart';
import 'package:raqimo/features/reports/domain/usecases/get_monthly_position.dart';
import 'package:raqimo/features/reports/domain/usecases/get_receivables_aging.dart';
import 'package:raqimo/features/reports/domain/usecases/get_top_customers.dart';

class _FakeInvoiceRepo implements InvoiceRepository {
  _FakeInvoiceRepo(this.result);
  final Either<Failure, List<InvoiceListItem>> result;
  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices({
    String? status,
    int? limit,
  }) async =>
      result;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeExpenseRepo implements ExpenseRepository {
  _FakeExpenseRepo(this.result);
  final Either<Failure, List<Expense>> result;
  @override
  Future<Either<Failure, List<Expense>>> getExpenses({
    String? category,
    int? limit,
  }) async =>
      result;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeHomeRepo implements HomeRepository {
  _FakeHomeRepo(this.result);
  final Either<Failure, HomeChange> result;
  @override
  Future<Either<Failure, HomeChange>> getChange() async => result;
}

class _FakeAccountHealthRepo implements AccountHealthRepository {
  _FakeAccountHealthRepo(this.result);
  final Either<Failure, AccountReadiness> result;
  @override
  Future<Either<Failure, AccountReadiness>> getAccountHealth() async => result;
}

class _FakeReportsRepo implements ReportsRepository {
  _FakeReportsRepo({
    required this.topCustomers,
    required this.aging,
    required this.forecast,
    required this.position,
  });
  final Either<Failure, List<TopCustomer>> topCustomers;
  final Either<Failure, List<AgingBucket>> aging;
  final Either<Failure, CashFlowForecast> forecast;
  final Either<Failure, MonthlyPosition> position;

  @override
  Future<Either<Failure, List<TopCustomer>>> getTopCustomers({
    DateTime? from,
    DateTime? to,
  }) async =>
      topCustomers;

  @override
  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging() async =>
      aging;

  @override
  Future<Either<Failure, CashFlowForecast>> getCashFlowForecast({
    int days = 90,
  }) async =>
      forecast;

  @override
  Future<Either<Failure, MonthlyPosition>> getMonthlyPosition() async =>
      position;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

const CashFlowForecast _forecast = CashFlowForecast(
  expectedTotal: 1,
  fromInstallments: 1,
  fromOpenInvoices: 1,
  overdueAmount: 0,
);
const MonthlyPosition _position = MonthlyPosition(
  monthlyRevenue: 1,
  monthlyExpenses: 1,
  monthlyNet: 0,
  burning: false,
  monthlyBurn: 0,
  runwayMonths: null,
  expectedInflow90d: 0,
);
const TopCustomer _customer = TopCustomer(customerId: 'c1', name: 'Acme', total: 10);
const AgingBucket _bucket = AgingBucket(label: '1_30', total: 5, count: 1);
const AccountReadiness _readiness = AccountReadiness(
  percent: 88,
  completed: 7,
  total: 8,
  missing: <ReadinessItem>[
    ReadinessItem(key: 'tax_number', labelEn: 'Add tax', labelAr: 'ضريبة'),
  ],
);
final InvoiceListItem _paidInvoice = InvoiceListItem(
  id: 'i1',
  invoiceNumber: 'INV',
  customerName: 'C',
  total: 100,
  amountPaid: 100,
  currencyCode: 'EGP',
  status: InvoiceStatus.paid,
  issuedAt: DateTime(2026, 1, 1),
  dueAt: null,
);

HomeCubit _buildCubit({
  Either<Failure, List<InvoiceListItem>>? invoices,
  Either<Failure, List<TopCustomer>>? topCustomers,
  Either<Failure, List<AgingBucket>>? aging,
  Either<Failure, AccountReadiness>? readiness,
}) {
  final _FakeReportsRepo reports = _FakeReportsRepo(
    topCustomers: topCustomers ?? right(<TopCustomer>[_customer]),
    aging: aging ?? right(<AgingBucket>[_bucket]),
    forecast: right(_forecast),
    position: right(_position),
  );
  return HomeCubit(
    GetHomeSummary(
      _FakeInvoiceRepo(invoices ?? right(<InvoiceListItem>[_paidInvoice])),
      _FakeExpenseRepo(right(<Expense>[])),
      _FakeHomeRepo(right(const HomeChange())),
    ),
    GetAccountReadiness(_FakeAccountHealthRepo(readiness ?? right(_readiness))),
    GetTopCustomers(reports),
    GetReceivablesAging(reports),
    GetCashFlowForecast(reports),
    GetMonthlyPosition(reports),
    const GetSmartTips(),
  );
}

void main() {
  test('load() resolves every section independently to data/empty', () async {
    final HomeCubit cubit = _buildCubit();

    await cubit.load();

    expect(cubit.state.summary, isA<SectionData<HomeSummary>>());
    expect(cubit.state.readiness, isA<SectionData<AccountReadiness>>());
    expect(cubit.state.bestCustomers, isA<SectionData<List<TopCustomer>>>());
    expect(cubit.state.moneyOnTheWay, isA<SectionData<List<AgingBucket>>>());
    expect(cubit.state.forecast, isA<SectionData<CashFlowForecast>>());
    expect(cubit.state.monthlyPosition, isA<SectionData<MonthlyPosition>>());
    // Tips are derived after the sections resolve (overdue bucket + healthy
    // net profit => at least one tip).
    expect(cubit.state.tips, isA<SectionData<List<SmartTip>>>());

    await cubit.close();
  });

  test('tips resolve to SectionEmpty when nothing is worth saying', () async {
    // No overdue, nothing owed, full collection, not burning, no profit.
    final HomeCubit cubit = _buildCubit(
      invoices: right(<InvoiceListItem>[]),
      topCustomers: right(<TopCustomer>[]),
      aging: right(<AgingBucket>[]),
    );

    await cubit.load();

    expect(cubit.state.tips, isA<SectionEmpty<List<SmartTip>>>());
    await cubit.close();
  });

  test('a failing summary degrades ONLY its section — others stay loaded',
      () async {
    final HomeCubit cubit = _buildCubit(
      invoices: left(const ServerFailure()),
    );

    await cubit.load();

    expect(cubit.state.summary, isA<SectionError<HomeSummary>>());
    // The rest of the screen must remain live.
    expect(cubit.state.readiness, isA<SectionData<AccountReadiness>>());
    expect(cubit.state.bestCustomers, isA<SectionData<List<TopCustomer>>>());
    expect(cubit.state.moneyOnTheWay, isA<SectionData<List<AgingBucket>>>());
    expect(cubit.state.forecast, isA<SectionData<CashFlowForecast>>());
    expect(cubit.state.monthlyPosition, isA<SectionData<MonthlyPosition>>());

    await cubit.close();
  });

  test('a failing readiness degrades ONLY its section', () async {
    final HomeCubit cubit = _buildCubit(
      readiness: left(const ServerFailure()),
    );

    await cubit.load();

    expect(cubit.state.readiness, isA<SectionError<AccountReadiness>>());
    expect(cubit.state.summary, isA<SectionData<HomeSummary>>());

    await cubit.close();
  });

  test('an empty top-customers list resolves to SectionEmpty', () async {
    final HomeCubit cubit = _buildCubit(
      topCustomers: right(<TopCustomer>[]),
    );

    await cubit.load();

    expect(cubit.state.bestCustomers, isA<SectionEmpty<List<TopCustomer>>>());

    await cubit.close();
  });
}
