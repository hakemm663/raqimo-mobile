import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../cubit/forgot_password_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/otp_input_field.dart';
import 'reset_password_page.dart';

/// Length of the recovery OTP (Supabase Auth is configured for 8 digits).
const int kOtpLength = 8;

/// Seconds the "Resend code" button stays locked after a send.
const int kResendCooldownSeconds = 60;

class OtpVerificationPage extends StatelessWidget {
  const OtpVerificationPage({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgotPasswordCubit>(
      // A fresh cubit purely to drive "resend" from this screen.
      create: (_) => getIt<ForgotPasswordCubit>(),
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

  void _continue() {
    FocusScope.of(context).unfocus();
    context.push(
      '/reset-password',
      extra: ResetPasswordArgs(email: widget.email, token: _code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canResend = _secondsLeft == 0;
    final bool codeComplete = _code.length == kOtpLength;

    return BlocListener<ForgotPasswordCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormSuccess) {
          _startCooldown(); // a new code was sent
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('A new code is on its way.')));
        } else if (state is FormFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: AuthShell(
        title: 'Enter the code',
        subtitle: 'We sent an $kOtpLength-digit code to ${widget.email}.',
        onBack: () => context.pop(),
        children: <Widget>[
          const _SuccessBanner(message: 'OTP code sent successfully.'),
          const SizedBox(height: 24),
          OtpInputField(
            length: kOtpLength,
            onChanged: (String v) => setState(() => _code = v),
            onCompleted: (_) => FocusScope.of(context).unfocus(),
          ),
          const SizedBox(height: 28),
          GradientButton(
            label: 'Continue',
            onPressed: codeComplete ? _continue : null,
          ),
          const SizedBox(height: 16),
          Center(
            child: canResend
                ? TextButton(
                    onPressed: _resend,
                    child: const Text('Resend code'),
                  )
                : Text(
                    'Resend code in ${_secondsLeft}s',
                    style: AppTextStyles.body.copyWith(color: Theme.of(context).hintColor),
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
          const Icon(Icons.check_circle_outline, color: AppColors.positive, size: 20),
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
