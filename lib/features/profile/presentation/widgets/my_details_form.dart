import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/my_profile_cubit.dart';
import '../pages/account_page.dart' show EmailLine;
import 'person_card.dart';

/// An employee's own name and phone. The e-mail is their sign-in, so it is
/// shown and not edited.
class MyDetailsForm extends StatefulWidget {
  const MyDetailsForm({required this.state, super.key});

  final MyProfileReady state;

  @override
  State<MyDetailsForm> createState() => _MyDetailsFormState();
}

class _MyDetailsFormState extends State<MyDetailsForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.state.profile.name);
  late final TextEditingController _phone =
      TextEditingController(text: widget.state.profile.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocListener<MyProfileCubit, MyProfileState>(
      listener: (BuildContext context, MyProfileState s) {
        if (s is! MyProfileReady) return;
        if (s.saved) {
          RqToast.show(context, l.accountUpdated,
              variant: RqToastVariant.success);
        } else if (s.saveError != null) {
          RqToast.show(context, failureText(l, s.saveError!),
              variant: RqToastVariant.error);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(child: PersonAvatar(name: widget.state.profile.name, size: 88)),
          const SizedBox(height: AppSpacing.xl),
          RqGroup.form(title: l.settingsMyDetails, children: <Widget>[
            RqField(controller: _name, label: l.accountMyName),
            RqField(
              controller: _phone,
              label: l.accountPhone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
            ),
            EmailLine(widget.state.profile.email),
          ]),
          const SizedBox(height: AppSpacing.xl),
          RqButton.primary(
            label: l.saveChanges,
            loading: widget.state.saving,
            onPressed: () {
              FocusScope.of(context).unfocus();
              context
                  .read<MyProfileCubit>()
                  .save(name: _name.text, phone: _phone.text);
            },
          ),
        ],
      ),
    );
  }
}
