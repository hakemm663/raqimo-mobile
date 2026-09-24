import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/verify_password_reset_otp.dart';

/// Verifies the emailed recovery OTP. On success a recovery session is live
/// and the UI advances to the set-new-password screen; on failure the code
/// was wrong/expired and the boxes shake red.
class OtpVerificationCubit extends Cubit<FormSubmissionState> {
  final VerifyPasswordResetOtp _verifyPasswordResetOtp;

  OtpVerificationCubit(this._verifyPasswordResetOtp) : super(const FormIdle());

  Future<void> verify({required String email, required String token}) async {
    emit(const FormSubmitting());
    final result = await _verifyPasswordResetOtp(
      VerifyPasswordResetOtpParams(email: email, token: token),
    );
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'That code is invalid or expired.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }
}
