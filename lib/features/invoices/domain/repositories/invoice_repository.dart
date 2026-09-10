import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/invoice_line_item.dart';
import '../entities/invoice_list_item.dart';

abstract interface class InvoiceRepository {
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices({String? status});

  Future<Either<Failure, InvoiceListItem>> createInvoice({
    String? customerId,
    required String currencyCode,
    required double discount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueAt,
  });

  Future<Either<Failure, Unit>> voidInvoice(String id);
  Future<Either<Failure, String>> getShareLink(String id);
}
