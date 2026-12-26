import '../entities/home_summary.dart';
import '../repositories/home_repository.dart';
import 'get_home_summary.dart';

/// Reads the last saved Home summary off the device for instant first paint,
/// before [GetHomeSummary] revalidates over the network. Returns null when
/// there is no saved copy (first run, or cleared on sign-out) — the card then
/// shows a skeleton. Best-effort, so it returns a plain value, not an Either.
class GetCachedHomeSummary {
  const GetCachedHomeSummary(this._repository);

  final HomeRepository _repository;

  Future<HomeSummary?> call(HomeSummaryParams params) =>
      _repository.cachedSummary(period: params.period, from: params.from, to: params.to);
}
