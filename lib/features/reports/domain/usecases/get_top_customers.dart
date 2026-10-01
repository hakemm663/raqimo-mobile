import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetTopCustomersParams {
  const GetTopCustomersParams({this.from, this.to});
  final DateTime? from;
  final DateTime? to;

  /// Defer to the backend's default window (90 days) — used by the Home
  /// "best customers" card so it matches the website.
  static const GetTopCustomersParams defaultPeriod = GetTopCustomersParams();
}

class GetTopCustomers {
  const GetTopCustomers(this._repository);
  final ReportsRepository _repository;

  Future<Either<Failure, List<TopCustomer>>> call(
          GetTopCustomersParams params) =>
      _repository.getTopCustomers(from: params.from, to: params.to);
}
