import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/password_rules.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart' show PasswordChange;
import '../../../auth/presentation/widgets/password_rules_checklist.dart';
import '../cubit/security_cubit.dart';

/// Changes the password, or adds the first one for a Google account. Closes
/// with true when it is done.
class PasswordSheet extends StatefulWidget {
  const PasswordSheet({required this.cubit, required this.hasPassword, super.key});

  final SecurityCubit cubit;
  final bool hasPassword;

  @override
  State<PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<PasswordSheet> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _repeat = TextEditingController();
  bool _hidden = true;
  String? _currentError;
  String? _nextError;
  String? _repeatError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  bool get _ready =>
      (!widget.hasPassword || _current.text.isNotEmpty) && PasswordRules.isValid(_next.text) && _repeat.text.isNotEmpty;

  void _typed(String _) => setState(() => _currentError = _nextError = _repeatError = null);

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (_next.text != _repeat.text) return setState(() => _repeatError = l.authPasswordsMismatch);
    FocusScope.of(context).unfocus();
    final Either<Failure, PasswordChange> r = await widget.cubit
        .changePassword(current: widget.hasPassword ? _current.text : null, next: _next.text);
    if (!mounted) return;
    r.fold((Failure f) => setState(() => _repeatError = failureText(l, f)), (PasswordChange c) {
      switch (c) {
        case PasswordChange.done:
          Navigator.of(context).pop(true);
        case PasswordChange.wrongCurrent:
          setState(() => _currentError = l.secWrong);
        case PasswordChange.sameAsOld:
          setState(() => _nextError = l.secSame);
        case PasswordChange.signInAgain:
          setState(() => _repeatError = l.secAgain);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Widget eye = IconButton(
      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      tooltip: _hidden ? l.authShowPassword : l.authHidePassword,
      onPressed: () => setState(() => _hidden = !_hidden),
    );
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return AutofillGroup(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        if (widget.hasPassword) ...<Widget>[
          RqField(
            controller: _current,
            label: l.secCurrent,
            obscureText: _hidden,
            errorText: _currentError,
            textDirection: TextDirection.ltr,
            autofillHints: const <String>[AutofillHints.password],
            textInputAction: TextInputAction.next,
            suffix: eye,
            onChanged: _typed,
          ),
          gap,
        ],
        RqField(
          controller: _next,
          label: l.authNewPassword,
          obscureText: _hidden,
          errorText: _nextError,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>[AutofillHints.newPassword],
          textInputAction: TextInputAction.next,
          suffix: widget.hasPassword ? null : eye,
          onChanged: _typed,
        ),
        gap,
        PasswordRulesChecklist(password: _next.text),
        gap,
        RqField(
          controller: _repeat,
          label: l.secRepeat,
          obscureText: _hidden,
          errorText: _repeatError,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>[AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onChanged: _typed,
        ),
        const SizedBox(height: AppSpacing.xl),
        BlocBuilder<SecurityCubit, SecurityTask>(
          bloc: widget.cubit,
          builder: (_, SecurityTask task) => RqButton.primary(
            label: widget.hasPassword ? l.secChange : l.secAdd,
            loading: task == SecurityTask.password,
            onPressed: _ready ? _save : null,
          ),
        ),
      ]),
    );
  }
}
