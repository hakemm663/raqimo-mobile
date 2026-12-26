import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shell/shell_skeleton.dart';
import '../../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../../features/auth/presentation/cubit/auth_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../error/error_messages.dart';
import '../../error/failures.dart';
import '../../widgets/raqimo_button.dart';
import '../business_context.dart';

/// `/start` — shown after sign-in until the active business is known. The
/// router leaves it by itself once the context is [BusinessContextLoaded].
class BusinessGatePage extends StatefulWidget {
  const BusinessGatePage({super.key});

  @override
  State<BusinessGatePage> createState() => _BusinessGatePageState();
}

class _BusinessGatePageState extends State<BusinessGatePage> {
  @override
  void initState() {
    super.initState();
    // Covers a session that resolved before the app-level listener mounted.
    if (context.read<BusinessContextCubit>().state is BusinessContextInitial) {
      _load();
    }
  }

  void _load() {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is Authenticated) {
      context.read<BusinessContextCubit>().load(userId: auth.user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<BusinessContextCubit, BusinessContextState>(
      builder: (BuildContext context, BusinessContextState state) =>
          state is! BusinessContextError && state is! BusinessContextEmpty
              ? ShellSkeleton(label: l.gateLoading)
              : Scaffold(
                  body: SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: switch (state) {
                            BusinessContextError(:final Failure failure) => _GateMessage(
                                icon: failure is NetworkFailure ? Icons.cloud_off_rounded : Icons.error_outline_rounded,
                                title: l.gateErrorTitle,
                                body: failure is NetworkFailure ? l.gateOfflineBody : l.gateErrorBody,
                                action: RaqimoButton.filled(onPressed: _load, label: l.retry),
                              ),
                            BusinessContextEmpty() => _GateMessage(
                                icon: Icons.storefront_rounded,
                                title: l.gateEmptyTitle,
                                body: l.gateEmptyBody,
                                action: const _CreateBusinessForm(),
                              ),
                            BusinessContextInitial() ||
                            BusinessContextLoading() ||
                            BusinessContextLoaded() =>
                              const SizedBox.shrink(),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }
}

class _GateMessage extends StatelessWidget {
  const _GateMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 44),
        const SizedBox(height: 16),
        Text(title, style: text.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        action,
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.read<AuthCubit>().signOut(),
          child: Text(AppLocalizations.of(context)!.signOut),
        ),
      ],
    );
  }
}

class _CreateBusinessForm extends StatefulWidget {
  const _CreateBusinessForm();

  @override
  State<_CreateBusinessForm> createState() => _CreateBusinessFormState();
}

class _CreateBusinessFormState extends State<_CreateBusinessForm> {
  final TextEditingController _name = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || _name.text.trim().isEmpty) return;
    final String fallback = AppLocalizations.of(context)!.gateErrorBody;
    setState(() {
      _sending = true;
      _error = null;
    });
    final Failure? failure = await context.read<BusinessContextCubit>().createFirst(_name.text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = failure == null ? null : mapFailureToMessage(failure, fallback: fallback);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        TextField(
          controller: _name,
          maxLength: 160,
          enabled: !_sending,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: l.gateNameLabel,
            errorText: _error,
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        RaqimoButton.filled(
          onPressed: _name.text.trim().isEmpty ? null : _submit,
          loading: _sending,
          label: l.gateCreate,
        ),
      ],
    );
  }
}
