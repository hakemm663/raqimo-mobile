import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';

class SignInCubit extends Cubit<FormSubmissionState> {
  final SignInWithEmail _signInWithEmail;
  final SignInWithGoogle _signInWithGoogle;

  SignInCubit(this._signInWithEmail, this._signInWithGoogle) : super(const FormIdle());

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
}
