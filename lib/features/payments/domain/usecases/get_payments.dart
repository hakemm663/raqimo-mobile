import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class GetPaymentsParams {
  const GetPaymentsParams({this.invoiceId});
  final String? invoiceId;
}

class GetPayments {
  const GetPayments(this._repository);
  final PaymentRepository _repository;

  Future<Either<Failure, List<Payment>>> call(GetPaymentsParams params) =>
      _repository.getPayments(invoiceId: params.invoiceId);
}
