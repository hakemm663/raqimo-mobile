import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/settings/local_settings_store.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/shake_widget.dart';
import '../cubit/sign_in_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignInCubit>(
      create: (_) => getIt<SignInCubit>(),
      child: const _SignInView(),
    );
  }
}

class _SignInView extends StatefulWidget {
  const _SignInView();

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  // Server-side failure UI: red fields + a shake + a banner. Cleared as soon
  // as the user edits either field.
  String? _errorMessage;
  int _shakeTrigger = 0;
  bool _obscure = true;
  bool _rememberMe = getIt<LocalSettingsStore>().rememberMe;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorMessage != null) setState(() => _errorMessage = null);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      getIt<LocalSettingsStore>().setRememberMe(_rememberMe);
      context.read<SignInCubit>().submit(
            email: _email.text.trim(),
            password: _password.text,
          );
    }
  }

  void _google() {
    getIt<LocalSettingsStore>().setRememberMe(_rememberMe);
    context.read<SignInCubit>().submitWithGoogle();
  }

  void _apple() {
    getIt<LocalSettingsStore>().setRememberMe(_rememberMe);
    context.read<SignInCubit>().submitWithApple();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasError = _errorMessage != null;
    return BlocListener<SignInCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormFailure) {
          setState(() {
            _errorMessage = state.message;
            _shakeTrigger++; // triggers the shake
          });
        }
        // On success AuthCubit picks up the new session and the router
        // redirects to /home automatically.
      },
      child: AuthShell(
        title: 'Welcome back',
        subtitle: 'Sign in to keep track of your business.',
        errorBanner: hasError ? AuthErrorBanner(message: _errorMessage!) : null,
        children: <Widget>[
          Form(
            key: _formKey,
            child: ShakeWidget(
              shakeTrigger: _shakeTrigger,
              child: Column(
                children: <Widget>[
                  AuthTextField(
                    controller: _email,
                    label: 'Email',
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.email],
                    hasError: hasError,
                    onChanged: (_) => _clearError(),
                    validator: (String? v) =>
                        (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _password,
                    label: 'Password',
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.password],
                    hasError: hasError,
                    onChanged: (_) => _clearError(),
                    suffix: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                    ),
                    validator: (String? v) =>
                        (v == null || v.length < 6) ? 'At least 6 characters' : null,
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              InkWell(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: Checkbox(
                          value: _rememberMe,
                          onChanged: (bool? v) => setState(() => _rememberMe = v ?? false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Remember me'),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/forgot-password'),
                child: const Text('Forgot password?'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          BlocBuilder<SignInCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GradientButton(
                label: 'Sign in',
                loading: state is FormSubmitting,
                onPressed: _submit,
              );
            },
          ),
          const SizedBox(height: 16),
          const AuthOrDivider(),
          const SizedBox(height: 16),
          BlocBuilder<SignInCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GoogleSignInButton(
                loading: state is FormSubmitting,
                onPressed: _google,
              );
            },
          ),
          // iOS-only: Sign in with Apple (App Store 4.8 requirement).
          // The button uses the native platform style and auto-adapts to
          // dark/light mode via SignInWithAppleButton.style parameter.
          if (Platform.isIOS) ...<Widget>[
            const SizedBox(height: 12),
            BlocBuilder<SignInCubit, FormSubmissionState>(
              builder: (BuildContext context, FormSubmissionState state) {
                return SignInWithAppleButton(
                  onPressed: state is FormSubmitting ? () {} : _apple,
                  style: Theme.of(context).brightness == Brightness.dark
                      ? SignInWithAppleButtonStyle.white
                      : SignInWithAppleButtonStyle.black,
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                  height: 54,
                );
              },
            ),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text("Don't have an account?"),
              TextButton(
                onPressed: () => context.push('/sign-up'),
                child: const Text('Sign up'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
