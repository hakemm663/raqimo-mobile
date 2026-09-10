import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/report_summary.dart';
import '../repositories/reports_repository.dart';

class GetReceivablesAging implements UseCase<List<AgingBucket>, NoParams> {
  const GetReceivablesAging(this._repository);
  final ReportsRepository _repository;

  @override
  Future<Either<Failure, List<AgingBucket>>> call(NoParams params) =>
      _repository.getReceivablesAging();
}
