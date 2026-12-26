import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/shake_widget.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/forgot_password_cubit.dart';
import '../cubit/otp_verification_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/otp_input_field.dart';

/// Length of the recovery OTP (Supabase Auth is configured for 8 digits).
const int kOtpLength = 8;

/// Seconds the "Resend code" button stays locked after a send.
const int kResendCooldownSeconds = 60;

class OtpVerificationPage extends StatelessWidget {
  const OtpVerificationPage({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<OtpVerificationCubit>(
            create: (_) => getIt<OtpVerificationCubit>()),
        // A separate cubit purely to drive "resend" from this screen.
        BlocProvider<ForgotPasswordCubit>(
            create: (_) => getIt<ForgotPasswordCubit>()),
      ],
      child: _OtpView(email: email),
    );
  }
}

class _OtpView extends StatefulWidget {
  const _OtpView({required this.email});

  final String email;

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  String _code = '';
  bool _hasError = false;
  String? _errorMessage;
  int _shakeTrigger = 0;
  int _secondsLeft = kResendCooldownSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = kResendCooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _resend() {
    context.read<ForgotPasswordCubit>().submit(widget.email);
  }

  void _verify() {
    FocusScope.of(context).unfocus();
    // Mark recovery in progress BEFORE verifying: a successful verifyOTP
    // establishes a session, and the router must not bounce us to /home.
    context.read<AuthCubit>().inPasswordRecovery = true;
    context
        .read<OtpVerificationCubit>()
        .verify(email: widget.email, token: _code);
  }

  @override
  Widget build(BuildContext context) {
    final bool canResend = _secondsLeft == 0;
    final bool codeComplete = _code.length == kOtpLength;

    return MultiBlocListener(
      listeners: <BlocListener<dynamic, dynamic>>[
        BlocListener<OtpVerificationCubit, FormSubmissionState>(
          listener: (BuildContext context, FormSubmissionState state) {
            if (state is FormSuccess) {
              context.push('/reset-password');
            } else if (state is FormFailure) {
              // Wrong/expired code — stay, shake red, show why, allow retry.
              context.read<AuthCubit>().inPasswordRecovery = false;
              setState(() {
                _hasError = true;
                _errorMessage = state.message;
                _shakeTrigger++;
              });
            }
          },
        ),
        BlocListener<ForgotPasswordCubit, FormSubmissionState>(
          listener: (BuildContext context, FormSubmissionState state) {
            if (state is FormSuccess) {
              _startCooldown();
              AppSnackbar.info(
                  context, AppLocalizations.of(context)!.authNewCodeSent);
            } else if (state is FormFailure) {
              AppSnackbar.error(context, state.message);
            }
          },
        ),
      ],
      child: AuthShell(
        title: AppLocalizations.of(context)!.authEnterCode,
        subtitle: AppLocalizations.of(context)!
            .authCodeSentTo(kOtpLength, widget.email),
        onBack: () {
          context.read<AuthCubit>().inPasswordRecovery = false;
          context.pop();
        },
        children: <Widget>[
          if (_errorMessage != null)
            AuthErrorBanner(message: _errorMessage!)
          else
            _SuccessBanner(message: AppLocalizations.of(context)!.authOtpSent),
          const SizedBox(height: 24),
          ShakeWidget(
            shakeTrigger: _shakeTrigger,
            child: OtpInputField(
              length: kOtpLength,
              hasError: _hasError,
              onChanged: (String v) => setState(() {
                _code = v;
                _hasError = false; // clear the red state as the user edits
                _errorMessage = null;
              }),
              onCompleted: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          const SizedBox(height: 28),
          BlocBuilder<OtpVerificationCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GradientButton(
                label: AppLocalizations.of(context)!.authContinue,
                loading: state is FormSubmitting,
                onPressed: codeComplete ? _verify : null,
              );
            },
          ),
          const SizedBox(height: 16),
          Center(
            child: canResend
                ? TextButton(
                    onPressed: _resend,
                    child: Text(AppLocalizations.of(context)!.authResendCode))
                : Text(
                    'Resend code in ${_secondsLeft}s',
                    style: AppTextStyles.body
                        .copyWith(color: Theme.of(context).hintColor),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.positive.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.positive.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.check_circle_outline,
              color: AppColors.positive, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.body.copyWith(color: AppColors.positive),
            ),
          ),
        ],
      ),
    );
  }
}
