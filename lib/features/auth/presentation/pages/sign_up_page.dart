import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/utils/password_rules.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/ui/ui.dart';
import '../cubit/sign_up_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/provider_error_text.dart';
import '../widgets/password_rules_checklist.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignUpCubit>(
      create: (_) => getIt<SignUpCubit>(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _businessName = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  bool _obscure = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _businessName.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<SignUpCubit>().submit(
            email: _email.text.trim(),
            password: _password.text,
            displayName: _name.text.trim(),
            businessName: _businessName.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignUpCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormFailure) {
          AppSnackbar.error(context, signInErrorText(AppLocalizations.of(context)!, state.message));
        }
      },
      child: AuthShell(
        title: AppLocalizations.of(context)!.authCreateAccountTitle,
        subtitle: AppLocalizations.of(context)!.authCreateAccountSubtitle,
        onBack: () => context.pop(),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                AuthTextField(
                  controller: _businessName,
                  label: AppLocalizations.of(context)!.authBusinessName,
                  prefixIcon: Icons.storefront_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (String? v) =>
                      (v == null || v.trim().isEmpty) ? AppLocalizations.of(context)!.authRequired : null,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _name,
                  label: AppLocalizations.of(context)!.authYourName,
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.name],
                  validator: (String? v) =>
                      (v == null || v.trim().isEmpty) ? AppLocalizations.of(context)!.authRequired : null,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _email,
                  label: AppLocalizations.of(context)!.authEmail,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.email],
                  validator: (String? v) =>
                      (v == null || !v.contains('@')) ? AppLocalizations.of(context)!.authInvalidEmail : null,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _password,
                  label: AppLocalizations.of(context)!.authPassword,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  onChanged: (_) => setState(() {}), // live-refresh the checklist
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
          BlocBuilder<SignUpCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return RqButton.primary(
                label: AppLocalizations.of(context)!.authCreateAccount,
                loading: state is FormSubmitting,
                onPressed: _submit,
              );
            },
          ),
          const SizedBox(height: 16),
          const AuthOrDivider(),
          const SizedBox(height: 16),
          BlocBuilder<SignUpCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GoogleSignInButton(
                loading: state is FormSubmitting,
                onPressed: () => context.read<SignUpCubit>().submitWithGoogle(),
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(AppLocalizations.of(context)!.authHaveAccount),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(AppLocalizations.of(context)!.authSignIn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
