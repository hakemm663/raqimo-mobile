import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetReportSummaryParams {
  const GetReportSummaryParams({required this.from, required this.to});
  final DateTime from;
  final DateTime to;
}

class GetReportSummary {
  const GetReportSummary(this._repository);
  final ReportsRepository _repository;

  Future<Either<Failure, ReportSummary>> call(GetReportSummaryParams params) =>
      _repository.getSummary(from: params.from, to: params.to);
}
