import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../entities/invoice_line_item.dart';
import '../entities/invoice_list_item.dart';

abstract interface class InvoiceRepository {
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices({
    String? status,
    int? limit,
  });

  Future<Either<Failure, Invoice>> getInvoice(String id);

  Future<Either<Failure, Invoice>> createInvoice({
    String? customerId,
    required String currency,
    required double discountAmount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueDate,
    DateTime? issueDate,
  });

  Future<Either<Failure, Unit>> voidInvoice(String id);

  Future<Either<Failure, String>> shareInvoice(String id);

  /// Transition an invoice's status (draft/sent/partial/paid/overdue/void).
  Future<Either<Failure, Invoice>> updateStatus(String id, String status);
}
