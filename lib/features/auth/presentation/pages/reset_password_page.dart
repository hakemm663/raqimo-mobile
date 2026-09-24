import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/utils/password_rules.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../cubit/reset_password_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_rules_checklist.dart';

/// Arguments carried from the OTP screen: the verified email and the code
/// the user typed. The code is consumed (verified) here, at the moment the
/// new password is submitted — see [ResetPasswordCubit].
class ResetPasswordArgs {
  final String email;
  final String token;
  const ResetPasswordArgs({required this.email, required this.token});
}

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({required this.args, super.key});

  final ResetPasswordArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ResetPasswordCubit>(
      create: (_) => getIt<ResetPasswordCubit>(),
      child: _ResetPasswordView(args: args),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView({required this.args});

  final ResetPasswordArgs args;

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  bool _obscure = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<ResetPasswordCubit>().submit(
            email: widget.args.email,
            token: widget.args.token,
            newPassword: _password.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPasswordCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
        // On success the recovery session signs the user in and the router
        // redirects to /home automatically.
      },
      child: AuthShell(
        title: 'Set a new password',
        subtitle: 'Choose a strong password for your account.',
        onBack: () => context.pop(),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                AuthTextField(
                  controller: _password,
                  label: 'New password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  onChanged: (_) => setState(() {}),
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                  ),
                  validator: (String? v) => PasswordRules.isValid(v ?? '')
                      ? null
                      : "Password doesn't meet the requirements",
                ),
                const SizedBox(height: 12),
                PasswordRulesChecklist(password: _password.text),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _confirmPassword,
                  label: 'Confirm password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  suffix: IconButton(
                    icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                  ),
                  validator: (String? v) =>
                      (v != _password.text) ? 'Passwords do not match' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          BlocBuilder<ResetPasswordCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GradientButton(
                label: 'Update password',
                loading: state is FormSubmitting,
                onPressed: _submit,
              );
            },
          ),
        ],
      ),
    );
  }
}
