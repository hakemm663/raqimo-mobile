import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/payment.dart';

abstract interface class PaymentRepository {
  Future<Either<Failure, List<Payment>>> getPayments({String? invoiceId});

  Future<Either<Failure, Payment>> recordPayment({
    String? invoiceId,
    required double amount,
    required String currency,
    String? method,
    String? reference,
    DateTime? paidAt,
  });

  Future<Either<Failure, Unit>> deletePayment(String id);
}
