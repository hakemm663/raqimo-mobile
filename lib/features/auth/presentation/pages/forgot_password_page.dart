import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../cubit/forgot_password_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgotPasswordCubit>(
      create: (_) => getIt<ForgotPasswordCubit>(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<ForgotPasswordCubit>().submit(_email.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormFailure) {
          AppSnackbar.error(context, state.message);
        } else if (state is FormSuccess) {
          // Code sent — move to the OTP entry screen, carrying the email.
          context.push('/verify-otp', extra: _email.text.trim());
        }
      },
      builder: (BuildContext context, FormSubmissionState state) {
        return AuthShell(
          title: AppLocalizations.of(context)!.authResetPasswordTitle,
          subtitle: "Enter your email and we'll send you a code.",
          onBack: () => context.pop(),
          children: <Widget>[
            Form(
              key: _formKey,
              child: AuthTextField(
                controller: _email,
                label: AppLocalizations.of(context)!.authEmail,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.email],
                validator: (String? v) =>
                    (v == null || !v.contains('@')) ? AppLocalizations.of(context)!.authInvalidEmail : null,
              ),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: AppLocalizations.of(context)!.authSendOtp,
              loading: state is FormSubmitting,
              onPressed: _submit,
            ),
          ],
        );
      },
    );
  }
}
