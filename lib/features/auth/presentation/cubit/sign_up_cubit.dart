import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/sign_up_with_email.dart';

class SignUpCubit extends Cubit<FormSubmissionState> {
  final SignUpWithEmail _signUpWithEmail;

  SignUpCubit(this._signUpWithEmail) : super(const FormIdle());

  Future<void> submit({
    required String email,
    required String password,
    required String displayName,
    required String businessName,
  }) async {
    emit(const FormSubmitting());
    final result = await _signUpWithEmail(
      SignUpWithEmailParams(
        email: email,
        password: password,
        displayName: displayName,
        businessName: businessName,
      ),
    );
    result.fold(
      (Failure f) => emit(
        FormFailure(
          mapFailureToMessage(
            f,
            showAuthDebugMessage: true,
            fallback: 'Could not create your account.',
          ),
        ),
      ),
      (_) => emit(const FormSuccess()),
    );
  }
}
