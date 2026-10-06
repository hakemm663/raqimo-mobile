import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

/// Triggers the native Apple ID sign-in flow and exchanges the resulting
/// identity token for a Supabase session.
///
/// On success the session arrives via [AuthRepository.watchAuthState]; the
/// [Unit] return only signals that the call completed without error.
/// iOS-only — the data source guards non-Apple platforms.
///
/// Cubit API for UX:
/// ```dart
/// final SignInWithApple _signInWithApple; // injected via constructor
///
/// Future<void> submitWithApple() async {
///   emit(const FormSubmitting());
///   final result = await _signInWithApple(const NoParams());
///   result.fold(
///     (f) => emit(FormFailure(mapFailureToMessage(f, showAuthDebugMessage: true,
///         fallback: 'Could not sign in with Apple.'))),
///     (_) => emit(const FormSuccess()),
///   );
/// }
/// ```
class SignInWithApple implements UseCase<Unit, NoParams> {
  final AuthRepository _repository;
  const SignInWithApple(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.signInWithApple();
}
