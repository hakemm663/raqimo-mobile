import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/confirm_password_reset.dart';

/// Final step of the forgot-password flow: verify the emailed OTP and set
/// the new password in one call (the single-use code is consumed exactly
/// once here). On success the recovery session signs the user in and the
/// router redirects to /home.
class ResetPasswordCubit extends Cubit<FormSubmissionState> {
  final ConfirmPasswordReset _confirmPasswordReset;

  ResetPasswordCubit(this._confirmPasswordReset) : super(const FormIdle());

  Future<void> submit({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    emit(const FormSubmitting());
    final result = await _confirmPasswordReset(
      ConfirmPasswordResetParams(
        email: email,
        token: token,
        newPassword: newPassword,
      ),
    );
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'That code is invalid or expired. Request a new one.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }
}
