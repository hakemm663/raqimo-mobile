import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/company.dart';

abstract interface class CompanyRepository {
  Future<Either<Failure, List<Company>>> getAll();
  Future<Either<Failure, CompanyAccount>> get(String id);
  Future<Either<Failure, Company>> save(CompanyDraft draft, {String? id});

  /// Its people and deals stay.
  Future<Either<Failure, Unit>> delete(String id);
  Future<Either<Failure, Unit>> addPerson(String personId, Company company);
}
