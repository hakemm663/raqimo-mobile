import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/gradient_button.dart';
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

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<SignInCubit>().submit(
            email: _email.text.trim(),
            password: _password.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInCubit, FormSubmissionState>(
      listener: (BuildContext context, FormSubmissionState state) {
        if (state is FormFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
        // On success AuthCubit picks up the new session and the router
        // redirects to /home automatically.
      },
      child: AuthShell(
        title: 'Welcome back',
        subtitle: 'Sign in to keep track of your business.',
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                AuthTextField(
                  controller: _email,
                  label: 'Email',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const <String>[AutofillHints.email],
                  validator: (String? v) =>
                      (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _password,
                  label: 'Password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  autofillHints: const <String>[AutofillHints.password],
                  validator: (String? v) =>
                      (v == null || v.length < 6) ? 'At least 6 characters' : null,
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push('/forgot-password'),
              child: const Text('Forgot password?'),
            ),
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
          GoogleSignInButton(
            onPressed: () => context.read<SignInCubit>().submitWithGoogle(),
          ),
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
