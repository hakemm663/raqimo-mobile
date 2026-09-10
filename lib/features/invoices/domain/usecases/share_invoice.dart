import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/invoice_repository.dart';

class ShareInvoice implements UseCase<String, String> {
  const ShareInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, String>> call(String id) =>
      _repository.shareInvoice(id);
}
