import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class RecordPaymentParams {
  const RecordPaymentParams({
    this.invoiceId,
    required this.amount,
    required this.currency,
    this.method,
    this.reference,
    this.paidAt,
  });

  final String? invoiceId;
  final double amount;
  final String currency;
  final String? method;
  final String? reference;
  final DateTime? paidAt;
}

class RecordPayment {
  const RecordPayment(this._repository);
  final PaymentRepository _repository;

  Future<Either<Failure, Payment>> call(RecordPaymentParams params) =>
      _repository.recordPayment(
        invoiceId: params.invoiceId,
        amount: params.amount,
        currency: params.currency,
        method: params.method,
        reference: params.reference,
        paidAt: params.paidAt,
      );
}
