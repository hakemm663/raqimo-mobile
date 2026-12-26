import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/repositories/auth_repository.dart' show PasswordChange;
import '../../../auth/domain/usecases/manage_sign_in.dart';

/// What is on its way right now; the page keeps its other buttons still.
enum SecurityTask { none, password, google, others }

class SecurityCubit extends Cubit<SecurityTask> {
  SecurityCubit(this._change, this._others, this._link, this._unlink) : super(SecurityTask.none);

  final ChangePassword _change;
  final SignOutOthers _others;
  final LinkGoogle _link;
  final UnlinkGoogle _unlink;

  /// [current] null: a first password for someone who signs in with Google.
  Future<Either<Failure, PasswordChange>> changePassword({required String? current, required String next}) =>
      _run(SecurityTask.password, () => _change((current: current, next: next)));

  Future<Either<Failure, Unit>> signOutOthers() => _run(SecurityTask.others, () => _others(const NoParams()));

  Future<Either<Failure, bool>> linkGoogle() => _run(SecurityTask.google, () => _link(const NoParams()));

  Future<Either<Failure, Unit>> unlinkGoogle() => _run(SecurityTask.google, () => _unlink(const NoParams()));

  Future<Either<Failure, T>> _run<T>(SecurityTask task, Future<Either<Failure, T>> Function() call) async {
    emit(task);
    final Either<Failure, T> r = await call();
    if (!isClosed) emit(SecurityTask.none);
    return r;
  }
}
