import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/diagnostics/startup_trace.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../reports/domain/entities/report_summary.dart';
import '../../../reports/domain/usecases/get_receivables_aging.dart';
import '../../../reports/domain/usecases/get_top_debtors.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/usecases/get_cached_home_summary.dart';
import '../../domain/usecases/get_home_summary.dart';
import 'home_state.dart' show HomeSection, SectionLoading, SectionData, SectionEmpty, SectionError, SectionOffline;

export 'home_state.dart' show HomeSection, SectionLoading, SectionData, SectionEmpty, SectionError, SectionOffline;

/// The four money periods the owner can switch between on the "Your money"
/// block. Backend preset windows; the home default is this month.
enum MoneyPeriod { month, days30, quarter, ytd }

extension MoneyPeriodApi on MoneyPeriod {
  String get api => switch (this) {
        MoneyPeriod.month => 'month',
        MoneyPeriod.days30 => '30d',
        MoneyPeriod.quarter => 'quarter',
        MoneyPeriod.ytd => 'ytd',
      };
}

/// What the "Owed to you" block needs in one shot: the aging buckets (for the
/// total, the late part and the bar) and the largest late balances.
class OwedData {
  const OwedData({required this.aging, required this.debtors});
  final List<AgingBucket> aging;
  final List<TopDebtor> debtors;

  bool get isEmpty => aging.every((AgingBucket b) => b.total == 0) && debtors.isEmpty;
}

/// Owner home state. "money" follows [period] and powers the "Your money"
/// block; "owed" powers the "Owed to you" block. Each section carries its own
/// loading / data / empty / offline / error.
class OwnerHomeState {
  const OwnerHomeState({
    required this.today,
    required this.money,
    required this.owed,
    required this.period,
  });

  /// Money for TODAY only (period=today via a one-day range) — powers the
  /// "Sales today" tile. Distinct from [money], which follows [period].
  final HomeSection<HomeSummary> today;
  final HomeSection<HomeSummary> money;
  final HomeSection<OwedData> owed;
  final MoneyPeriod period;

  factory OwnerHomeState.initial() => const OwnerHomeState(
        today: SectionLoading<HomeSummary>(),
        money: SectionLoading<HomeSummary>(),
        owed: SectionLoading<OwedData>(),
        period: MoneyPeriod.month,
      );

  OwnerHomeState copyWith({
    HomeSection<HomeSummary>? today,
    HomeSection<HomeSummary>? money,
    HomeSection<OwedData>? owed,
    MoneyPeriod? period,
  }) =>
      OwnerHomeState(
        today: today ?? this.today,
        money: money ?? this.money,
        owed: owed ?? this.owed,
        period: period ?? this.period,
      );
}

/// Loads the money-driven owner home blocks (Today money, Your money, Owed to
/// you). No burn-rate / 3-month averages: every figure is a real window from
/// GET /reports/home (period or a one-day range) or /reports/receivables-aging
/// and /reports/top-debtors. Nothing is computed in Dart.
class OwnerHomeCubit extends Cubit<OwnerHomeState> {
  OwnerHomeCubit(this._getSummary, this._getCached, this._getAging, this._getDebtors) : super(OwnerHomeState.initial());

  final GetHomeSummary _getSummary;
  final GetCachedHomeSummary _getCached;
  final GetReceivablesAging _getAging;
  final GetTopDebtors _getDebtors;

  /// First paint: show the last saved money figures at once (no network, no
  /// skeleton), then revalidate quietly. A returning user sees "Cash left"
  /// immediately on a cold start.
  ///
  /// [fresh] after switching business: the other one's figures go first.
  Future<void> load({bool fresh = false}) async {
    if (fresh) emit(OwnerHomeState.initial());
    await _paintSaved();
    await Future.wait<void>(<Future<void>>[_loadToday(), _loadMoney(state.period), _loadOwed()]);
  }

  /// Quiet revalidation with no loading flicker — the saved/old figures stay on
  /// screen and only change where the server differs. The lead calls this from
  /// live updates. A failed refresh keeps whatever is already shown.
  Future<void> refresh() async {
    await Future.wait<void>(<Future<void>>[_loadToday(), _loadMoney(state.period), _loadOwed()]);
  }

  Future<void> _paintSaved() async {
    final DateTime now = DateTime.now();
    final DateTime d = DateTime(now.year, now.month, now.day);
    final List<HomeSummary?> saved = await Future.wait<HomeSummary?>(<Future<HomeSummary?>>[
      _getCached(HomeSummaryParams(from: d, to: d)),
      _getCached(HomeSummaryParams(period: state.period.api)),
    ]);
    if (isClosed) return;
    final HomeSummary? today = saved[0];
    final HomeSummary? money = saved[1];
    emit(state.copyWith(
      today: today != null && state.today is SectionLoading<HomeSummary> ? SectionData<HomeSummary>(today) : null,
      money: money != null && state.money is SectionLoading<HomeSummary> ? SectionData<HomeSummary>(money) : null,
    ));
    if (today != null || money != null) StartupTrace.markSavedHomeVisible();
  }

  /// Keep the shown data when a revalidation only fails on the network: a saved
  /// copy stays visible (old) instead of collapsing to an offline/error card.
  HomeSection<T> _keep<T>(HomeSection<T> prev, HomeSection<T> next) =>
      (next is SectionOffline<T> || next is SectionError<T>) && prev is SectionData<T> ? prev : next;

  Future<void> _loadToday() async {
    final DateTime now = DateTime.now();
    final DateTime d = DateTime(now.year, now.month, now.day);
    final result = await _getSummary(HomeSummaryParams(from: d, to: d));
    if (isClosed) return;
    final HomeSection<HomeSummary> next =
        result.fold((Failure f) => _fail<HomeSummary>(f), (HomeSummary s) => SectionData<HomeSummary>(s));
    emit(state.copyWith(today: _keep<HomeSummary>(state.today, next)));
  }

  /// Switches the "Your money" window and reloads only that block.
  Future<void> setPeriod(MoneyPeriod period) async {
    if (period == state.period && state.money is SectionData<HomeSummary>) return;
    emit(state.copyWith(period: period, money: const SectionLoading<HomeSummary>()));
    await _loadMoney(period);
  }

  Future<void> _loadMoney(MoneyPeriod period) async {
    final result = await _getSummary(HomeSummaryParams(period: period.api));
    if (isClosed) return;
    final HomeSection<HomeSummary> next =
        result.fold((Failure f) => _fail<HomeSummary>(f), (HomeSummary s) => SectionData<HomeSummary>(s));
    emit(state.copyWith(money: _keep<HomeSummary>(state.money, next)));
  }

  Future<void> _loadOwed() async {
    final agingRes = await _getAging(const NoParams());
    final debtorsRes = await _getDebtors(3);
    if (isClosed) return;
    if (agingRes.isLeft()) {
      emit(state.copyWith(owed: _keep<OwedData>(state.owed, _fail<OwedData>(agingRes.getLeft().toNullable()!))));
      return;
    }
    final List<AgingBucket> aging = agingRes.getOrElse((_) => const <AgingBucket>[]);
    final List<TopDebtor> debtors = debtorsRes.getOrElse((_) => const <TopDebtor>[]);
    final OwedData data = OwedData(aging: aging, debtors: debtors);
    emit(state.copyWith(owed: data.isEmpty ? const SectionEmpty<OwedData>() : SectionData<OwedData>(data)));
  }

  HomeSection<T> _fail<T>(Failure f) => switch (f) {
        NetworkFailure() => SectionOffline<T>(),
        _ => SectionError<T>(mapFailureToMessage(f, fallback: 'Could not load.')),
      };
}
