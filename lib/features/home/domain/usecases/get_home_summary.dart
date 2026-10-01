import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/home_summary.dart';
import '../repositories/home_repository.dart';

/// Returns the Home KPIs straight from the backend home-dashboard report — the
/// single source of truth for both mobile and web. The backend computes the
/// amounts AND the real period-over-period change %s, so there is no
/// client-side aggregation to drift from the website.
class GetHomeSummary implements UseCase<HomeSummary, NoParams> {
  const GetHomeSummary(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, HomeSummary>> call(NoParams params) =>
      _repository.getSummary();
}
