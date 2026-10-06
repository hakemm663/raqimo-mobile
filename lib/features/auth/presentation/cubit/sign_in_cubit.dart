import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/sign_in_with_apple.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';

class SignInCubit extends Cubit<FormSubmissionState> {
  final SignInWithEmail _signInWithEmail;
  final SignInWithGoogle _signInWithGoogle;
  final SignInWithApple _signInWithApple;

  SignInCubit(
    this._signInWithEmail,
    this._signInWithGoogle,
    this._signInWithApple,
  ) : super(const FormIdle());

  Future<void> submit({required String email, required String password}) async {
    emit(const FormSubmitting());
    final result = await _signInWithEmail(
      SignInWithEmailParams(email: email, password: password),
    );
    result.fold(
      (Failure f) => emit(
        FormFailure(
          // Deliberately generic — never reveal whether the email exists.
          // NetworkFailure still maps to its own "No internet" message.
          mapFailureToMessage(f, fallback: 'Wrong email or password.'),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }

  Future<void> submitWithGoogle() async {
    emit(const FormSubmitting());
    final result = await _signInWithGoogle(const NoParams());
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'Could not sign in with Google.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }

  /// Triggers the native Apple ID sign-in sheet (iOS 13+ only).
  ///
  /// UX: add a `SignInWithAppleButton` (from the `sign_in_with_apple` package)
  /// to [SignInPage] that calls `context.read<SignInCubit>().submitWithApple()`
  /// on press. Wrap in `if (Platform.isIOS)` or use [SignInWithApple.isAvailable]
  /// to render the button only on Apple platforms.
  Future<void> submitWithApple() async {
    emit(const FormSubmitting());
    final result = await _signInWithApple(const NoParams());
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'Could not sign in with Apple.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }
}
