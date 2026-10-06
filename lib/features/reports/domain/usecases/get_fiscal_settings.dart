import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/fiscal_settings.dart';
import '../repositories/reports_repository.dart';

class GetFiscalSettings implements UseCase<FiscalSettings, NoParams> {
  const GetFiscalSettings(this._repository);
  final ReportsRepository _repository;

  @override
  Future<Either<Failure, FiscalSettings>> call(NoParams _) =>
      _repository.getFiscalSettings();
}
