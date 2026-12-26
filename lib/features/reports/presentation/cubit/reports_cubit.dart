import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../home/domain/entities/home_summary.dart';
import '../../../home/domain/usecases/get_home_summary.dart';
import '../../domain/entities/decisions_report.dart';
import '../../domain/entities/report_summary.dart';
import '../../domain/usecases/get_decisions.dart';
import '../../domain/usecases/get_expenses_by_category.dart';
import '../../domain/usecases/get_cash_flow.dart';
import '../../domain/usecases/get_report_summary.dart';
import '../../domain/usecases/get_top_customers.dart';
import '../../domain/usecases/get_top_debtors.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(
    this._getSummary,
    this._getCashFlow,
    this._getTopCustomers,
    this._getExpensesByCategory,
    this._getTopDebtors,
    this._getDecisions,
    this._getMoney, {
    required String Function() currencyProvider,
  })  : _currencyProvider = currencyProvider,
        super(const ReportsLoading(ReportsPeriod.month));

  final GetReportSummary _getSummary;
  final GetCashFlow _getCashFlow;
  final GetTopCustomers _getTopCustomers;
  final GetExpensesByCategory _getExpensesByCategory;
  final GetTopDebtors _getTopDebtors;
  final GetDecisions _getDecisions;
  final GetHomeSummary _getMoney;
  final String Function() _currencyProvider;

  /// Monotonically increasing request counter. When a new load starts the
  /// counter advances; any response whose seq no longer matches is dropped,
  /// so a slow previous-period response never overwrites newer data.
  int _seq = 0;

  Future<void> load([ReportsPeriod period = ReportsPeriod.month]) async {
    final int seq = ++_seq;

    // Keep old data visible (dimmed) while the new period loads; only show
    // the full skeleton on the very first load.
    final ReportsState prev = state;
    if (prev is ReportsLoaded) {
      emit(prev.copyWith(refreshing: true, period: period));
    } else {
      emit(ReportsLoading(period));
    }

    final ({DateTime from, DateTime to}) r = period.range();
    final DateTime today = DateTime.now();
    final ({DateTime from, DateTime to}) before = period.previousRange();

    final List<dynamic> results = await Future.wait(<Future<dynamic>>[
      _getSummary(GetReportSummaryParams(from: r.from, to: r.to)),
      _getCashFlow(CashFlowParams(from: DateTime(today.year, today.month - 5), to: today)),
      _getTopCustomers(GetTopCustomersParams(from: r.from, to: r.to)),
      _getExpensesByCategory(GetExpensesByCategoryParams(from: r.from, to: r.to)),
      _getTopDebtors(5),
      _getDecisions(period.apiPeriod),
      _getSummary(GetReportSummaryParams(from: before.from, to: before.to)),
      _getMoney(HomeSummaryParams(period: period.apiPeriod)),
    ]);

    // Stale check: if the user already tapped another period, discard.
    if (seq != _seq || isClosed) return;

    final summaryRes = results[0] as Either<Failure, ReportSummary>;
    if (summaryRes.isLeft()) {
      final Failure f =
          summaryRes.getLeft().getOrElse(() => const UnknownFailure());
      emit(ReportsError(
          mapFailureToMessage(f, fallback: 'Could not load reports.'), period));
      return;
    }

    CardData<List<T>> cardListOf<T>(dynamic either) {
      final res = either as Either<Failure, List<T>>;
      return res.fold(
        (_) => CardErr<List<T>>(),
        (data) => CardOk<List<T>>(data),
      );
    }

    final decisionsRes = results[5] as Either<Failure, DecisionsReport>;

    emit(ReportsLoaded(
      period: period,
      refreshing: false,
      summary: summaryRes.getOrElse((_) => throw StateError('checked')),
      previousSummary: (results[6] as Either<Failure, ReportSummary>).toNullable(),
      monthsResult: cardListOf<CashFlowPoint>(results[1]),
      moneyResult: (results[7] as Either<Failure, HomeSummary>)
          .fold((_) => const CardErr<HomeSummary>(), CardOk<HomeSummary>.new),
      topCustomersResult: cardListOf<TopCustomer>(results[2]),
      expensesResult: cardListOf<ExpenseByCategory>(results[3]),
      topDebtorsResult: cardListOf<TopDebtor>(results[4]),
      decisionsResult: decisionsRes.fold(
          (_) => const CardErr<DecisionsReport>(),
          (d) => CardOk<DecisionsReport>(d)),
      currencyCode: _currencyProvider(),
    ));
  }
}
