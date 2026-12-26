import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../reports/domain/entities/report_summary.dart';
import '../../../reports/domain/usecases/get_cash_flow_forecast.dart';
import '../../../reports/domain/usecases/get_monthly_position.dart';
import '../../../reports/domain/usecases/get_receivables_aging.dart';
import '../../../reports/domain/usecases/get_top_customers.dart';
import '../../domain/entities/account_readiness.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/smart_tip.dart';
import '../../domain/usecases/get_account_readiness.dart';
import '../../domain/usecases/get_home_summary.dart';
import '../../domain/usecases/get_smart_tips.dart';
import 'home_state.dart';

/// Orchestrates every Home section. Depends only on use cases (never on
/// repositories or data sources). Each section loads independently and in
/// parallel; a failing endpoint degrades only its own card via a
/// [SectionError] — it never blanks the screen.
class HomeCubit extends Cubit<HomeState> {
  final GetHomeSummary _getHomeSummary;
  final GetAccountReadiness _getAccountReadiness;
  final GetTopCustomers _getTopCustomers;
  final GetReceivablesAging _getReceivablesAging;
  final GetCashFlowForecast _getCashFlowForecast;
  final GetMonthlyPosition _getMonthlyPosition;
  final GetSmartTips _getSmartTips;

  HomeCubit(
    this._getHomeSummary,
    this._getAccountReadiness,
    this._getTopCustomers,
    this._getReceivablesAging,
    this._getCashFlowForecast,
    this._getMonthlyPosition,
    this._getSmartTips,
  ) : super(HomeState.initial());

  /// Loads (or refreshes) all sections. Uses the backend's canonical default
  /// windows (no explicit period), so the numbers match the website exactly.
  Future<void> load() async {
    emit(HomeState.initial());
    await Future.wait<void>(<Future<void>>[
      _loadSummary(),
      _loadReadiness(),
      _loadBestCustomers(),
      _loadMoneyOnTheWay(),
      _loadForecast(),
      _loadMonthlyPosition(),
    ]);
    // Tips are derived from the now-resolved sections (no extra fetch).
    _deriveTips();
  }

  /// Builds the ranked smart tips from whatever sections resolved to data —
  /// a failed section simply contributes nothing. Pure derivation lives in
  /// [GetSmartTips]; the cubit only forwards the already-loaded signals.
  void _deriveTips() {
    T? dataOf<T>(HomeSection<T> section) =>
        section is SectionData<T> ? section.data : null;

    final List<SmartTip> tips = _getSmartTips(
      SmartTipsInput(
        summary: dataOf<HomeSummary>(state.summary),
        topCustomers: dataOf<List<TopCustomer>>(state.bestCustomers),
        aging: dataOf<List<AgingBucket>>(state.moneyOnTheWay),
        monthlyPosition: dataOf<MonthlyPosition>(state.monthlyPosition),
      ),
    );

    emit(
      state.copyWith(
        tips: tips.isEmpty
            ? const SectionEmpty<List<SmartTip>>()
            : SectionData<List<SmartTip>>(tips),
      ),
    );
  }

  Future<void> _loadReadiness() async {
    final result = await _getAccountReadiness(const NoParams());
    emit(
      state.copyWith(
        readiness: result.fold(
          (Failure f) =>
              SectionError<AccountReadiness>(_msg(f, 'your account setup')),
          (AccountReadiness d) => SectionData<AccountReadiness>(d),
        ),
      ),
    );
  }

  Future<void> _loadSummary() async {
    final result = await _getHomeSummary(HomeSummaryParams.month);
    emit(
      state.copyWith(
        summary: result.fold(
          (Failure f) => _fail<HomeSummary>(f, 'summary'),
          (HomeSummary d) => SectionData<HomeSummary>(d),
        ),
      ),
    );
  }

  Future<void> _loadBestCustomers() async {
    final result = await _getTopCustomers(GetTopCustomersParams.defaultPeriod);
    emit(
      state.copyWith(
        bestCustomers: result.fold(
          (Failure f) =>
              SectionError<List<TopCustomer>>(_msg(f, 'your best customers')),
          (List<TopCustomer> d) => d.isEmpty
              ? const SectionEmpty<List<TopCustomer>>()
              : SectionData<List<TopCustomer>>(d),
        ),
      ),
    );
  }

  Future<void> _loadMoneyOnTheWay() async {
    final result = await _getReceivablesAging(const NoParams());
    emit(
      state.copyWith(
        moneyOnTheWay: result.fold(
          (Failure f) =>
              SectionError<List<AgingBucket>>(_msg(f, 'your receivables')),
          (List<AgingBucket> d) => d.isEmpty
              ? const SectionEmpty<List<AgingBucket>>()
              : SectionData<List<AgingBucket>>(d),
        ),
      ),
    );
  }

  Future<void> _loadForecast() async {
    final result =
        await _getCashFlowForecast(const GetCashFlowForecastParams(days: 90));
    emit(
      state.copyWith(
        forecast: result.fold(
          (Failure f) => SectionError<CashFlowForecast>(_msg(f, 'the forecast')),
          (CashFlowForecast d) => SectionData<CashFlowForecast>(d),
        ),
      ),
    );
  }

  Future<void> _loadMonthlyPosition() async {
    final result = await _getMonthlyPosition(const NoParams());
    emit(
      state.copyWith(
        monthlyPosition: result.fold(
          (Failure f) =>
              SectionError<MonthlyPosition>(_msg(f, 'your monthly position')),
          (MonthlyPosition d) => SectionData<MonthlyPosition>(d),
        ),
      ),
    );
  }

  String _msg(Failure f, String what) => mapFailureToMessage(
        f,
        fallback: "Couldn't load $what. Pull to refresh.",
      );

  /// Maps a failure to the right section state: a distinct [SectionOffline]
  /// for no-connectivity, otherwise [SectionError] with a message.
  HomeSection<T> _fail<T>(Failure f, String what) => switch (f) {
        NetworkFailure() => SectionOffline<T>(),
        _ => SectionError<T>(_msg(f, what)),
      };
}
