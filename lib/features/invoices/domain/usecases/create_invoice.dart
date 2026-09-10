import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice_line_item.dart';
import '../entities/invoice_list_item.dart';
import '../repositories/invoice_repository.dart';

class CreateInvoice implements UseCase<InvoiceListItem, CreateInvoiceParams> {
  const CreateInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, InvoiceListItem>> call(CreateInvoiceParams params) =>
      _repository.createInvoice(
        customerId: params.customerId,
        currencyCode: params.currencyCode,
        discount: params.discount,
        vatRate: params.vatRate,
        items: params.items,
        notes: params.notes,
        dueAt: params.dueAt,
      );
}

class CreateInvoiceParams {
  const CreateInvoiceParams({
    this.customerId,
    required this.currencyCode,
    required this.discount,
    required this.vatRate,
    required this.items,
    this.notes,
    this.dueAt,
  });

  final String? customerId;
  final String currencyCode;
  final double discount;
  final double vatRate;
  final List<InvoiceLineItem> items;
  final String? notes;
  final DateTime? dueAt;
}
