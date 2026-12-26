import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/company.dart';
import '../repositories/company_repository.dart';

class GetCompanies {
  const GetCompanies(this._repo);
  final CompanyRepository _repo;
  Future<Either<Failure, List<Company>>> call() => _repo.getAll();
}

class GetCompany {
  const GetCompany(this._repo);
  final CompanyRepository _repo;
  Future<Either<Failure, CompanyAccount>> call(String id) => _repo.get(id);
}

class SaveCompany {
  const SaveCompany(this._repo);
  final CompanyRepository _repo;
  Future<Either<Failure, Company>> call(CompanyDraft draft, {String? id}) => _repo.save(draft, id: id);
}

class DeleteCompany {
  const DeleteCompany(this._repo);
  final CompanyRepository _repo;
  Future<Either<Failure, Unit>> call(String id) => _repo.delete(id);
}

class AddPersonToCompany {
  const AddPersonToCompany(this._repo);
  final CompanyRepository _repo;
  Future<Either<Failure, Unit>> call(String personId, Company company) => _repo.addPerson(personId, company);
}
