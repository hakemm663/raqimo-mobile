import '../../../reports/domain/entities/report_summary.dart';
import '../../domain/entities/account_readiness.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/smart_tip.dart';

/// One independently-loading section of the Home screen. Each card observes
/// its own [HomeSection] so a single failing endpoint degrades only that
/// card — the rest of the screen stays live. Exhaustive `switch` in the UI.
sealed class HomeSection<T> {
  const HomeSection();
}

final class SectionLoading<T> extends HomeSection<T> {
  const SectionLoading();
}

final class SectionData<T> extends HomeSection<T> {
  final T data;
  const SectionData(this.data);
}

/// The call succeeded but there is nothing to show (e.g. no customers yet).
final class SectionEmpty<T> extends HomeSection<T> {
  const SectionEmpty();
}

final class SectionError<T> extends HomeSection<T> {
  final String message;
  const SectionError(this.message);
}

/// No connectivity. Distinct from [SectionError] so the card can prompt a
/// retry-when-online rather than a generic failure.
final class SectionOffline<T> extends HomeSection<T> {
  const SectionOffline();
}

/// Composite Home state: one [HomeSection] per screen area. Immutable; the
/// cubit rebuilds it with [copyWith] as each section resolves. Widgets select
/// the single field they render (smallest-scope rebuilds).
final class HomeState {
  final HomeSection<HomeSummary> summary;
  final HomeSection<AccountReadiness> readiness;
  final HomeSection<List<TopCustomer>> bestCustomers;
  final HomeSection<List<AgingBucket>> moneyOnTheWay;
  final HomeSection<CashFlowForecast> forecast;
  final HomeSection<MonthlyPosition> monthlyPosition;

  /// Derived, ranked insights (see `GetSmartTips`). Computed after the other
  /// sections resolve, from the data they already fetched.
  final HomeSection<List<SmartTip>> tips;

  const HomeState({
    required this.summary,
    required this.readiness,
    required this.bestCustomers,
    required this.moneyOnTheWay,
    required this.forecast,
    required this.monthlyPosition,
    required this.tips,
  });

  /// Every section starts in its loading state.
  factory HomeState.initial() => const HomeState(
        summary: SectionLoading<HomeSummary>(),
        readiness: SectionLoading<AccountReadiness>(),
        bestCustomers: SectionLoading<List<TopCustomer>>(),
        moneyOnTheWay: SectionLoading<List<AgingBucket>>(),
        forecast: SectionLoading<CashFlowForecast>(),
        monthlyPosition: SectionLoading<MonthlyPosition>(),
        tips: SectionLoading<List<SmartTip>>(),
      );

  HomeState copyWith({
    HomeSection<HomeSummary>? summary,
    HomeSection<AccountReadiness>? readiness,
    HomeSection<List<TopCustomer>>? bestCustomers,
    HomeSection<List<AgingBucket>>? moneyOnTheWay,
    HomeSection<CashFlowForecast>? forecast,
    HomeSection<MonthlyPosition>? monthlyPosition,
    HomeSection<List<SmartTip>>? tips,
  }) {
    return HomeState(
      summary: summary ?? this.summary,
      readiness: readiness ?? this.readiness,
      bestCustomers: bestCustomers ?? this.bestCustomers,
      moneyOnTheWay: moneyOnTheWay ?? this.moneyOnTheWay,
      forecast: forecast ?? this.forecast,
      monthlyPosition: monthlyPosition ?? this.monthlyPosition,
      tips: tips ?? this.tips,
    );
  }
}
