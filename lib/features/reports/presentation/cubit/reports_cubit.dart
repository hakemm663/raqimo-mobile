import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/report_summary.dart';
import '../../domain/usecases/get_expenses_by_category.dart';
import '../../domain/usecases/get_receivables_aging.dart';
import '../../domain/usecases/get_report_series.dart';
import '../../domain/usecases/get_report_summary.dart';
import '../../domain/usecases/get_top_customers.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(
    this._getSummary,
    this._getSeries,
    this._getTopCustomers,
    this._getExpensesByCategory,
    this._getAging, {
    required String Function() currencyProvider,
  })  : _currencyProvider = currencyProvider,
        super(const ReportsLoading(ReportsPeriod.thisMonth));

  final GetReportSummary _getSummary;
  final GetReportSeries _getSeries;
  final GetTopCustomers _getTopCustomers;
  final GetExpensesByCategory _getExpensesByCategory;
  final GetReceivablesAging _getAging;
  final String Function() _currencyProvider;

  Future<void> load([ReportsPeriod period = ReportsPeriod.thisMonth]) async {
    emit(ReportsLoading(period));
    final ({DateTime from, DateTime to}) r = period.range();

    // Fetch every section in parallel — the summary is the only hard
    // dependency; the rest degrade to empty on failure so one flaky
    // endpoint doesn't blank the whole screen.
    final results = await Future.wait(<Future<dynamic>>[
      _getSummary(GetReportSummaryParams(from: r.from, to: r.to)),
      _getSeries(GetReportSeriesParams(from: r.from, to: r.to)),
      _getTopCustomers(GetTopCustomersParams(from: r.from, to: r.to)),
      _getExpensesByCategory(
          GetExpensesByCategoryParams(from: r.from, to: r.to)),
      _getAging(const NoParams()),
    ]);

    final summaryRes = results[0] as Either<Failure, ReportSummary>;
    if (summaryRes.isLeft()) {
      final Failure f =
          summaryRes.getLeft().getOrElse(() => const UnknownFailure());
      emit(ReportsError(
          mapFailureToMessage(f, fallback: 'Could not load reports.'), period));
      return;
    }

    List<T> listOf<T>(dynamic either) =>
        (either as Either<Failure, List<T>>).getOrElse((_) => <T>[]);

    emit(ReportsLoaded(
      period: period,
      summary: summaryRes.getOrElse((_) => throw StateError('checked')),
      series: listOf<TrendDataPoint>(results[1]),
      topCustomers: listOf<TopCustomer>(results[2]),
      expensesByCategory: listOf<ExpenseByCategory>(results[3]),
      aging: listOf<AgingBucket>(results[4]),
      currencyCode: _currencyProvider(),
    ));
  }
}
