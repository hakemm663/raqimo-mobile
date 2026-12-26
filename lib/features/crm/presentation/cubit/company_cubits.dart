import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/company.dart';
import '../../domain/usecases/company_usecases.dart';

typedef CompaniesView = ({List<Company> companies, bool canWrite});

class CompaniesCubit extends LoadCubit<CompaniesView> {
  CompaniesCubit(this._companies, super._access);
  final GetCompanies _companies;

  @override
  Future<Either<Failure, CompaniesView>> fetch(WorkspaceAccess? access) async => (await _companies())
      .map((List<Company> c) => (companies: companiesInOrder(c), canWrite: access?.canWrite('crm') ?? false));
}

typedef CompanyView = ({CompanyAccount account, bool canWrite});

class CompanyCubit extends LoadCubit<CompanyView> {
  CompanyCubit(this._company, super._access, this.id);
  final GetCompany _company;
  final String id;

  @override
  Future<Either<Failure, CompanyView>> fetch(WorkspaceAccess? access) async =>
      (await _company(id)).map((CompanyAccount a) => (account: a, canWrite: access?.canWrite('crm') ?? false));
}
