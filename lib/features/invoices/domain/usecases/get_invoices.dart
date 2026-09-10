import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice_list_item.dart';
import '../repositories/invoice_repository.dart';

class GetInvoices implements UseCase<List<InvoiceListItem>, GetInvoicesParams> {
  const GetInvoices(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, List<InvoiceListItem>>> call(GetInvoicesParams params) =>
      _repository.getInvoices(status: params.status);
}

class GetInvoicesParams {
  const GetInvoicesParams({this.status});
  final String? status;
}
