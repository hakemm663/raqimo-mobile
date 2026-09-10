import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/invoice_repository.dart';

class VoidInvoice implements UseCase<Unit, String> {
  const VoidInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) =>
      _repository.voidInvoice(id);
}
