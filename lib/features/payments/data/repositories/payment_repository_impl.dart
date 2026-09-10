import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_data_source.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this._remote);
  final PaymentRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Payment>>> getPayments({String? invoiceId}) async {
    try {
      return right(await _remote.getPayments(invoiceId: invoiceId));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Payment>> recordPayment({
    String? invoiceId,
    required double amount,
    required String currency,
    String? method,
    String? reference,
    DateTime? paidAt,
  }) async {
    try {
      return right(await _remote.recordPayment(
        invoiceId: invoiceId,
        amount: amount,
        currency: currency,
        method: method,
        reference: reference,
        paidAt: paidAt,
      ));
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deletePayment(String id) async {
    try {
      await _remote.deletePayment(id);
      return right(unit);
    } on BackendApiException catch (e) {
      return left(ServerFailure(debugMessage: e.message));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
