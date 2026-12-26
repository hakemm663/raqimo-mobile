import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../workspace/domain/entities/workspace_entities.dart';

/// The signed-in person, not the business: their own name, phone and role.
class MyProfile extends Equatable {
  const MyProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.roles,
  });

  final String name;
  final String phone;
  final String email;

  /// Role per business id.
  final Map<String, WorkRole> roles;

  @override
  List<Object?> get props => <Object?>[name, phone, email, roles];
}

abstract interface class MyProfileRepository {
  Future<Either<Failure, MyProfile>> get();
  Future<Either<Failure, Unit>> update({
    required String name,
    required String phone,
  });
}

class GetMyProfile implements UseCase<MyProfile, NoParams> {
  const GetMyProfile(this._repo);
  final MyProfileRepository _repo;

  @override
  Future<Either<Failure, MyProfile>> call(NoParams params) => _repo.get();
}

class UpdateMyProfile implements UseCase<Unit, ({String name, String phone})> {
  const UpdateMyProfile(this._repo);
  final MyProfileRepository _repo;

  @override
  Future<Either<Failure, Unit>> call(({String name, String phone}) params) =>
      _repo.update(name: params.name.trim(), phone: params.phone.trim());
}
