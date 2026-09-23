import 'package:fpdart/fpdart.dart';

import '../../../error/failures.dart';
import '../entities/business.dart';

abstract interface class BusinessRepository {
  /// All businesses owned by the signed-in account.
  Future<Either<Failure, List<BusinessSummary>>> getBusinesses();

  /// Creates a first business for a brand-new account.
  Future<Either<Failure, BusinessSummary>> createBusiness({required String name});
}
