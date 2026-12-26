import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/sign_in_with_apple.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';

/// Sentinel emitted when Google/Apple sign-in fails for a technical reason
/// (not cancellation). The page shows a friendly bilingual message and must
/// NOT mark the email/password fields red — the user did not mistype anything.
const String _kGoogleError = '_provider:google_unavailable';
const String _kAppleError = '_provider:apple_unavailable';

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
      (Failure f) {
        final String? msg = f is AuthFailure ? f.debugMessage : null;
        // User cancelled → show nothing.
        if (msg != null && msg.toLowerCase().contains('cancelled')) {
          emit(const FormIdle());
          return;
        }
        // Technical failure → log non-fatal, show friendly message.
        _logNonFatal('Google sign-in failed', f);
        emit(const FormFailure(_kGoogleError));
      },
      (_) => emit(const FormSuccess()),
    );
  }

  /// Triggers the native Apple ID sign-in sheet (iOS 13+ only).
  Future<void> submitWithApple() async {
    emit(const FormSubmitting());
    final result = await _signInWithApple(const NoParams());
    result.fold(
      (Failure f) {
        final String? msg = f is AuthFailure ? f.debugMessage : null;
        // User cancelled → show nothing.
        if (msg != null &&
            (msg.toLowerCase().contains('cancelled') ||
                msg.toLowerCase().contains('canceled') ||
                msg.toLowerCase().contains('aborted'))) {
          emit(const FormIdle());
          return;
        }
        _logNonFatal('Apple sign-in failed', f);
        emit(const FormFailure(_kAppleError));
      },
      (_) => emit(const FormSuccess()),
    );
  }

  /// Logs a non-fatal error to Crashlytics. No PII — only the technical
  /// failure type and its debug message.
  void _logNonFatal(String context, Failure f) {
    try {
      FirebaseCrashlytics.instance.recordError(
        '$context: ${f.runtimeType} — ${f.debugMessage ?? 'no detail'}',
        null,
        reason: context,
        fatal: false,
      );
    } catch (_) {
      // Crashlytics not initialised yet (e.g. first launch before Firebase
      // is ready). Swallow silently.
    }
  }
}
