import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/home_summary.dart';
import '../repositories/home_repository.dart';

/// Returns the Home KPIs straight from the backend home-dashboard report — the
/// single source of truth for both mobile and web. The backend computes the
/// amounts AND the real period-over-period change %s, so there is no
/// client-side aggregation to drift from the website.
/// Parameters for the home summary: which preset window to read, or a custom
/// [from]/[to] range (used for the "today" money tile).
class HomeSummaryParams {
  const HomeSummaryParams({this.period = 'month', this.from, this.to});
  final String period;
  final DateTime? from;
  final DateTime? to;

  static const HomeSummaryParams month = HomeSummaryParams();
}

class GetHomeSummary implements UseCase<HomeSummary, HomeSummaryParams> {
  const GetHomeSummary(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, HomeSummary>> call(HomeSummaryParams params) =>
      _repository.getSummary(period: params.period, from: params.from, to: params.to);
}
