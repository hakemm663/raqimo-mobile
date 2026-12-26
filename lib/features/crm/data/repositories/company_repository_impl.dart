import 'package:fpdart/fpdart.dart';

import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/company.dart';
import '../../domain/repositories/company_repository.dart';
import '../models/company_models.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  const CompanyRepositoryImpl(this._api);
  final BackendApiClient _api;
  static const String _path = '/crm/companies';

  @override
  Future<Either<Failure, List<Company>>> getAll() => _try(
      () async => unwrapList(await _api.getAll(_path)).whereType<Map<String, dynamic>>().map(companyFromJson).toList());

  @override
  Future<Either<Failure, CompanyAccount>> get(String id) =>
      _try(() async => companyAccountFromJson(unwrapObject(await _api.get('$_path/$id'))));

  @override
  Future<Either<Failure, Company>> save(CompanyDraft draft, {String? id}) =>
      _try(() async => companyFromJson(unwrapObject(id == null
          ? await _api.post(_path, body: companyToJson(draft))
          : await _api.patch('$_path/$id', body: companyToJson(draft)))));

  @override
  Future<Either<Failure, Unit>> delete(String id) => _try(() async {
        await _api.delete('$_path/$id');
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> addPerson(String personId, Company company) => _try(() async {
        // The name goes along: older screens read it from the person.
        await _api
            .patch('/customers/$personId', body: <String, dynamic>{'companyId': company.id, 'company': company.name});
        return unit;
      });

  Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
    try {
      return right(await call());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
