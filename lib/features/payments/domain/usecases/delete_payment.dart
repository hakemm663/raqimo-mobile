import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/payment_repository.dart';

/// Removes a payment recorded by mistake; the backend recalculates the
/// invoice's paid amount and status.
class DeletePayment implements UseCase<Unit, String> {
  const DeletePayment(this._repository);
  final PaymentRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.deletePayment(id);
}
