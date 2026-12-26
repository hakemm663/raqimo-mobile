import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/utils/password_rules.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/reset_password_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_rules_checklist.dart';

/// Final step of the forgot-password flow. Reached only after the OTP is
/// verified, so a recovery session is active and the password is set on it —
/// no token is needed here.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ResetPasswordCubit>(
      create: (_) => getIt<ResetPasswordCubit>(),
      child: const _ResetPasswordView(),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView();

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
      context.read<ResetPasswordCubit>().submit(_password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPasswordCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormFailure) {
          AppSnackbar.error(context, state.message);
        } else if (state is FormSuccess) {
          // Recovery complete — drop the flag and enter the app.
          context.read<AuthCubit>().inPasswordRecovery = false;
          context.go('/home');
        }
      },
      child: AuthShell(
        title: AppLocalizations.of(context)!.authSetNewPassword,
        subtitle: AppLocalizations.of(context)!.authSetNewPasswordSubtitle,
        onBack: () {
          context.read<AuthCubit>().inPasswordRecovery = false;
          context.pop();
        },
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                AuthTextField(
                  controller: _password,
                  label: AppLocalizations.of(context)!.authNewPassword,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  onChanged: (_) => setState(() {}),
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                    tooltip: _obscure
                        ? AppLocalizations.of(context)!.authShowPassword
                        : AppLocalizations.of(context)!.authHidePassword,
                  ),
                  validator: (String? v) =>
                      PasswordRules.isValid(v ?? '') ? null : "Password doesn't meet the requirements",
                ),
                const SizedBox(height: 12),
                PasswordRulesChecklist(password: _password.text),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _confirmPassword,
                  label: AppLocalizations.of(context)!.authConfirmPassword,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  suffix: IconButton(
                    icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    tooltip: _obscureConfirm
                        ? AppLocalizations.of(context)!.authShowPassword
                        : AppLocalizations.of(context)!.authHidePassword,
                  ),
                  validator: (String? v) =>
                      (v != _password.text) ? AppLocalizations.of(context)!.authPasswordsMismatch : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          BlocBuilder<ResetPasswordCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GradientButton(
                label: AppLocalizations.of(context)!.authUpdatePassword,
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
