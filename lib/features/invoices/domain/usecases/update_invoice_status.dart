import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class UpdateInvoiceStatusParams {
  const UpdateInvoiceStatusParams({required this.id, required this.status});
  final String id;
  final String status; // draft | sent | partial | paid | overdue | void
}

class UpdateInvoiceStatus {
  const UpdateInvoiceStatus(this._repository);
  final InvoiceRepository _repository;

  Future<Either<Failure, Invoice>> call(UpdateInvoiceStatusParams params) =>
      _repository.updateStatus(params.id, params.status);
}
