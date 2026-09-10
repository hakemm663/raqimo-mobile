import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetReportSeriesParams {
  const GetReportSeriesParams({required this.from, required this.to});
  final DateTime from;
  final DateTime to;
}

class GetReportSeries {
  const GetReportSeries(this._repository);
  final ReportsRepository _repository;

  Future<Either<Failure, List<TrendDataPoint>>> call(
          GetReportSeriesParams params) =>
      _repository.getSeries(from: params.from, to: params.to);
}
