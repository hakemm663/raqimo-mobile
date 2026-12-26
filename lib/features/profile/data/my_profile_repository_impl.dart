import 'package:fpdart/fpdart.dart';

import '../../../core/api/backend_api_client.dart';
import '../../../core/error/api_failure.dart';
import '../../../core/error/failures.dart';
import '../../workspace/domain/entities/workspace_entities.dart';
import '../domain/my_profile.dart';

/// GET and PATCH /me: every signed-in person may read and change their own row.
class MyProfileRemoteDataSource {
  const MyProfileRemoteDataSource(this._api);
  final BackendApiClient _api;

  Future<MyProfile> get() async => parse(await _api.get('/me'));

  Future<void> update({required String name, required String phone}) => _api
      .patch('/me', body: <String, String>{'fullName': name, 'phone': phone});

  static MyProfile parse(dynamic raw) {
    final Map<dynamic, dynamic> me = (raw is Map && raw['data'] is Map
        ? raw['data']
        : raw) as Map<dynamic, dynamic>;
    return MyProfile(
      name: me['full_name'] as String? ?? '',
      phone: me['phone'] as String? ?? '',
      email: me['email'] as String? ?? '',
      roles: <String, WorkRole>{
        for (final dynamic b
            in me['businesses'] as List<dynamic>? ?? const <dynamic>[])
          if (b is Map && b['id'] is String)
            b['id'] as String: workRoleFrom(b['role'] as String?),
      },
    );
  }
}

class MyProfileRepositoryImpl implements MyProfileRepository {
  const MyProfileRepositoryImpl(this._remote);
  final MyProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, MyProfile>> get() => _guard(_remote.get);

  @override
  Future<Either<Failure, Unit>> update(
          {required String name, required String phone}) =>
      _guard(() async {
        await _remote.update(name: name, phone: phone);
        return unit;
      });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right<Failure, T>(await run());
    } on BackendApiException catch (e) {
      return Left<Failure, T>(failureFromApi(e));
    }
  }
}
