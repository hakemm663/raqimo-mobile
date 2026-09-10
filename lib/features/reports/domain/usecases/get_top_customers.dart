import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetTopCustomersParams {
  const GetTopCustomersParams({required this.from, required this.to});
  final DateTime from;
  final DateTime to;
}

class GetTopCustomers {
  const GetTopCustomers(this._repository);
  final ReportsRepository _repository;

  Future<Either<Failure, List<TopCustomer>>> call(
          GetTopCustomersParams params) =>
      _repository.getTopCustomers(from: params.from, to: params.to);
}
