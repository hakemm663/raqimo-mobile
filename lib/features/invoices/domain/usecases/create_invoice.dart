import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invoice.dart';
import '../entities/invoice_line_item.dart';
import '../repositories/invoice_repository.dart';

class CreateInvoice implements UseCase<Invoice, CreateInvoiceParams> {
  const CreateInvoice(this._repository);
  final InvoiceRepository _repository;

  @override
  Future<Either<Failure, Invoice>> call(CreateInvoiceParams params) =>
      _repository.createInvoice(
        customerId: params.customerId,
        currency: params.currency,
        discountAmount: params.discountAmount,
        vatRate: params.vatRate,
        items: params.items,
        notes: params.notes,
        dueDate: params.dueDate,
        issueDate: params.issueDate,
      );
}

class CreateInvoiceParams {
  const CreateInvoiceParams({
    this.customerId,
    required this.currency,
    required this.discountAmount,
    required this.vatRate,
    required this.items,
    this.notes,
    this.dueDate,
    this.issueDate,
  });

  final String? customerId;
  final String currency;
  final double discountAmount;
  final double vatRate;
  final List<InvoiceLineItem> items;
  final String? notes;
  final DateTime? dueDate;
  final DateTime? issueDate;
}
