import 'package:fpdart/fpdart.dart';

import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../domain/ai_brief.dart';
import '../domain/checklist.dart';
import '../domain/settings_repositories.dart';
import 'settings_models.dart';

Future<Either<Failure, T>> _try<T>(Future<T> Function() call) async {
  try {
    return right(await call());
  } on BackendApiException catch (e) {
    return left(failureFromApi(e));
  } catch (e) {
    return left(UnknownFailure(debugMessage: e.toString()));
  }
}

Future<Either<Failure, Unit>> _do(Future<dynamic> Function() call) => _try(() async {
      await call();
      return unit;
    });

class KnowledgeRepositoryImpl implements KnowledgeRepository {
  const KnowledgeRepositoryImpl(this._api);
  final BackendApiClient _api;

  @override
  Future<Either<Failure, AiBrief>> getBrief() =>
      _try(() async => briefFromJson(unwrapObject(await _api.get('/businesses/profile'))));

  @override
  Future<Either<Failure, AiBrief>> saveBrief(AiBrief brief, {required bool withAutonomy}) =>
      _try(() async => briefFromJson(
          unwrapObject(await _api.put('/businesses/profile', body: briefToJson(brief, withAutonomy: withAutonomy)))));

  @override
  Future<Either<Failure, Unit>> learn(String website) async {
    try {
      await _api.post('/businesses/knowledge/learn', body: <String, dynamic>{'url': website});
      return right(unit);
    } on BackendApiException catch (e) {
      // Already reading, started here or on the website: show that instead.
      return e.statusCode == 409 ? right(unit) : left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<KnowledgeItem>>> getItems() =>
      _try(() async => unwrapList(await _api.get('/businesses/knowledge', query: <String, String?>{'limit': '100'}))
          .whereType<Map<String, dynamic>>()
          .map(knowledgeFromJson)
          .toList());

  @override
  Future<Either<Failure, Unit>> addNote({required String title, required String text}) => _do(() =>
      _api.post('/businesses/knowledge', body: <String, dynamic>{'title': title, 'content': text, 'kind': 'manual'}));

  @override
  Future<Either<Failure, Unit>> removeItem(String id) => _do(() => _api.delete('/businesses/knowledge/$id'));
}

class ChecklistRepositoryImpl implements ChecklistRepository {
  const ChecklistRepositoryImpl(this._api);
  final BackendApiClient _api;

  static const String _path = '/work/task-templates';

  @override
  Future<Either<Failure, List<Checklist>>> getAll() => _try(
      () async => unwrapList(await _api.get(_path)).whereType<Map<String, dynamic>>().map(checklistFromJson).toList());

  @override
  Future<Either<Failure, Unit>> save(Checklist list) => _do(() => list.id == null
      ? _api.post(_path, body: checklistToJson(list))
      : _api.patch('$_path/${list.id}', body: checklistToJson(list)));

  @override
  Future<Either<Failure, Unit>> setActive(String id, {required bool active}) =>
      _do(() => _api.patch('$_path/$id', body: <String, dynamic>{'active': active}));

  @override
  Future<Either<Failure, Unit>> delete(String id) => _do(() => _api.delete('$_path/$id'));

  @override
  Future<Either<Failure, int>> addSuggested() => _try(() async {
        final Map<String, dynamic> r = unwrapObject(await _api.post('$_path/seed-defaults'));
        return (r['created'] as num?)?.toInt() ?? 0;
      });
}
