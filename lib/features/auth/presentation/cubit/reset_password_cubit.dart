import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/update_password.dart';

/// Final step of the forgot-password flow: set the new password on the
/// recovery session established by OTP verification. On success the user is
/// signed in and the router redirects to /home.
class ResetPasswordCubit extends Cubit<FormSubmissionState> {
  final UpdatePassword _updatePassword;

  ResetPasswordCubit(this._updatePassword) : super(const FormIdle());

  Future<void> submit(String newPassword) async {
    emit(const FormSubmitting());
    final result = await _updatePassword(newPassword);
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'Could not update your password. Try again.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }
}
