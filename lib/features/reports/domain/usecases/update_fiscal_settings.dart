import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/fiscal_settings.dart';
import '../repositories/reports_repository.dart';

class UpdateFiscalSettings implements UseCase<FiscalSettings, FiscalSettings> {
  const UpdateFiscalSettings(this._repository);
  final ReportsRepository _repository;

  @override
  Future<Either<Failure, FiscalSettings>> call(FiscalSettings settings) =>
      _repository.updateFiscalSettings(settings);
}
