import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/account_readiness.dart';

abstract interface class AccountHealthRepository {
  /// Reads account readiness from `GET /notifications/account-health`.
  Future<Either<Failure, AccountReadiness>> getAccountHealth();
}
