import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class GetInvoice implements UseCase<Invoice, String> {
  const GetInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Invoice>> call(String id) =>
      _repository.getInvoice(id);
}
