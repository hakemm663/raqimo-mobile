import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/send_password_reset_email.dart';

class ForgotPasswordCubit extends Cubit<FormSubmissionState> {
  final SendPasswordResetEmail _sendPasswordResetEmail;

  ForgotPasswordCubit(this._sendPasswordResetEmail) : super(const FormIdle());

  Future<void> submit(String email) async {
    emit(const FormSubmitting());
    final result = await _sendPasswordResetEmail(email);
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'Could not send reset email.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }
}
