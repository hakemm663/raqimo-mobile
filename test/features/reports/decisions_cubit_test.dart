import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/reports/domain/entities/decisions_report.dart';
import 'package:raqimo/features/reports/domain/entities/fiscal_settings.dart';
import 'package:raqimo/features/reports/domain/entities/report_summary.dart';
import 'package:raqimo/features/reports/domain/repositories/reports_repository.dart';
import 'package:raqimo/features/reports/domain/usecases/get_decisions.dart';
import 'package:raqimo/features/reports/presentation/cubit/decisions_cubit.dart';

/// Hand-made fake. Only [getDecisions] is used by DecisionsCubit; the rest
/// throw to prove they are never touched.
class _FakeRepo implements ReportsRepository {
  _FakeRepo(this._decisions);
  final Either<Failure, DecisionsReport> _decisions;
  String? lastPeriod;

  @override
  Future<Either<Failure, DecisionsReport>> getDecisions({String period = 'month'}) async {
    lastPeriod = period;
    return _decisions;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());

  @override
  Future<Either<Failure, ReportSummary>> getSummary({required DateTime from, required DateTime to}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, List<CashFlowPoint>>> getCashFlow({DateTime? from, DateTime? to}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, List<TrendDataPoint>>> getSeries({required DateTime from, required DateTime to}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, List<TopCustomer>>> getTopCustomers({DateTime? from, DateTime? to}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, List<ExpenseByCategory>>> getExpensesByCategory(
          {required DateTime from, required DateTime to}) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, List<AgingBucket>>> getReceivablesAging() => throw UnimplementedError();
  @override
  Future<Either<Failure, CashFlowForecast>> getCashFlowForecast({int days = 90}) => throw UnimplementedError();
  @override
  Future<Either<Failure, MonthlyPosition>> getMonthlyPosition() => throw UnimplementedError();
  @override
  Future<Either<Failure, FiscalSettings>> getFiscalSettings() => throw UnimplementedError();
  @override
  Future<Either<Failure, FiscalSettings>> updateFiscalSettings(FiscalSettings settings) => throw UnimplementedError();
}

DecisionsReport _report({bool withDecisions = true}) => DecisionsReport(
      currency: 'EGP',
      decisions: withDecisions
          ? <Decision>[
              const Decision(
                code: 'cash_gap',
                severity: 'medium',
                amount: 1000,
                amountMeans: LocalizedText('', ''),
                title: LocalizedText('', ''),
                why: LocalizedText('', ''),
                action: LocalizedText('', ''),
                toSection: 'new-invoice',
              ),
            ]
          : const <Decision>[],
      products: const <DecisionProduct>[],
      previousCosts: const <ExpenseByCategory>[],
    );

void main() {
  test('loaded with decisions, forwards the period', () async {
    final _FakeRepo repo = _FakeRepo(right(_report()));
    final DecisionsCubit c = DecisionsCubit(GetDecisions(repo));
    await c.load(period: 'quarter');
    expect(repo.lastPeriod, 'quarter');
    expect(c.state, isA<DecisionsLoaded>());
  });

  test('no decisions -> DecisionsEmpty (still carries products/next90)', () async {
    final DecisionsCubit c = DecisionsCubit(GetDecisions(_FakeRepo(right(_report(withDecisions: false)))));
    await c.load();
    expect(c.state, isA<DecisionsEmpty>());
  });

  test('network failure -> DecisionsOffline', () async {
    final DecisionsCubit c = DecisionsCubit(GetDecisions(_FakeRepo(left(const NetworkFailure()))));
    await c.load();
    expect(c.state, isA<DecisionsOffline>());
  });

  test('server failure -> DecisionsError', () async {
    final DecisionsCubit c = DecisionsCubit(GetDecisions(_FakeRepo(left(const ServerFailure()))));
    await c.load();
    expect(c.state, isA<DecisionsError>());
  });
}
