import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_remote_data_source.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  const InvoiceRepositoryImpl(this._remote);
  final InvoiceRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices(
      {String? status, int? limit}) async {
    try {
      return right(await _remote.getInvoices(status: status, limit: limit));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Invoice>> getInvoice(String id) async {
    try {
      return right(await _remote.getInvoice(id));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Invoice>> createInvoice({
    String? customerId,
    required String currency,
    required double discountAmount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueDate,
    DateTime? issueDate,
  }) async {
    try {
      return right(await _remote.createInvoice(
        customerId: customerId,
        currency: currency,
        discountAmount: discountAmount,
        vatRate: vatRate,
        items: items,
        notes: notes,
        dueDate: dueDate,
        issueDate: issueDate,
      ));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> voidInvoice(String id) async {
    try {
      await _remote.voidInvoice(id);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> shareInvoice(String id) async {
    try {
      return right(await _remote.shareInvoice(id));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Invoice>> updateStatus(String id, String status) async {
    try {
      return right(await _remote.updateInvoice(id, status: status));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
