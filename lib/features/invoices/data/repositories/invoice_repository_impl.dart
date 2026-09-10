import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/invoice_line_item.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_remote_data_source.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  const InvoiceRepositoryImpl(this._remote);
  final InvoiceRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices({String? status}) async {
    try {
      return right(await _remote.getInvoices(status: status));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, InvoiceListItem>> createInvoice({
    String? customerId,
    required String currencyCode,
    required double discount,
    required double vatRate,
    required List<InvoiceLineItem> items,
    String? notes,
    DateTime? dueAt,
  }) async {
    try {
      return right(await _remote.createInvoice(
        customerId: customerId,
        currencyCode: currencyCode,
        discount: discount,
        vatRate: vatRate,
        items: items,
        notes: notes,
        dueAt: dueAt,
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
  Future<Either<Failure, String>> getShareLink(String id) async {
    try {
      return right(await _remote.getShareLink(id));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
