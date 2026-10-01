import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../entities/invoice_event.dart';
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

  /// Send a draft (the only manual status change; payments and the daily
  /// overdue sweep drive the rest). Returns the public link when available.
  Future<Either<Failure, String?>> sendInvoice(String id);

  Future<Either<Failure, List<InvoiceEvent>>> getTimeline(String id);

  /// The official PDF, rendered by the backend (same design the customer gets).
  Future<Either<Failure, List<int>>> downloadPdf(String id);

  Future<Either<Failure, Unit>> recordShared(String id, String channel);
}
