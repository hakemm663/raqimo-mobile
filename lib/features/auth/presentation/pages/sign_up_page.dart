import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../cubit/sign_up_cubit.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';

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
  final TextEditingController _name = TextEditingController();
  final TextEditingController _businessName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _businessName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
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
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: AuthShell(
        title: 'Create your account',
        subtitle: 'Set up your business in a minute.',
        onBack: () => context.pop(),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                AuthTextField(
                  controller: _name,
                  label: 'Your name',
                  prefixIcon: Icons.person_outline,
                  autofillHints: const <String>[AutofillHints.name],
                  validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _businessName,
                  label: 'Business name',
                  prefixIcon: Icons.storefront_outlined,
                  validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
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
                  autofillHints: const <String>[AutofillHints.newPassword],
                  validator: (String? v) =>
                      (v == null || v.length < 6) ? 'At least 6 characters' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          BlocBuilder<SignUpCubit, FormSubmissionState>(
            builder: (BuildContext context, FormSubmissionState state) {
              return GradientButton(
                label: 'Create account',
                loading: state is FormSubmitting,
                onPressed: _submit,
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('Already have an account?'),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Sign in'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
