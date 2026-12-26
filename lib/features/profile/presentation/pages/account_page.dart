import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';
import '../cubit/my_profile_cubit.dart';
import '../widgets/my_details_form.dart';
import '../widgets/person_card.dart';

/// My details. The owner edits the owner details of the business and may
/// delete the account; everyone else edits their own name and phone.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MyProfileCubit>(
        create: (_) => getIt<MyProfileCubit>()..load(),
        child: const _ByRole(),
      );
}

class _ByRole extends StatelessWidget {
  const _ByRole();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String businessId = getIt<BusinessContextCubit>().businessId ?? '';
    return Scaffold(
      appBar: RqAppBar(title: l.settingsMyDetails),
      body: BlocBuilder<MyProfileCubit, MyProfileState>(
        builder: (BuildContext context, MyProfileState state) => switch (state) {
          MyProfileLoading() => const RqSkeletonPage(),
          MyProfileFailed(:final Failure failure) => RqErrorState(
              title: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: () => context.read<MyProfileCubit>().load(),
            ),
          MyProfileReady() when state.profile.roles[businessId] == WorkRole.owner => BlocProvider<AccountCubit>(
              create: (_) => getIt<AccountCubit>()..load(businessId),
              child: _OwnerDetails(businessId: businessId),
            ),
          MyProfileReady() => ListView(
              padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
              children: <Widget>[MyDetailsForm(state: state)],
            ),
        },
      ),
    );
  }
}

class _OwnerDetails extends StatefulWidget {
  const _OwnerDetails({required this.businessId});
  final String businessId;

  @override
  State<_OwnerDetails> createState() => _OwnerDetailsState();
}

class _OwnerDetailsState extends State<_OwnerDetails> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _nameAr = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    _nameAr.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _listen(BuildContext context, AccountState state) {
    if (state is! AccountReady) return;
    if (!_filled) {
      _filled = true;
      _name.text = state.profile.ownerName;
      _nameAr.text = state.profile.ownerNameAr;
      _phone.text = state.profile.phone;
    }
    final String? error = state.saveError ?? state.deleteError;
    if (state.justSaved) {
      RqToast.show(context, AppLocalizations.of(context)!.accountUpdated, variant: RqToastVariant.success);
    } else if (error != null) {
      RqToast.show(context, error, variant: RqToastVariant.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AuthState auth = context.watch<AuthCubit>().state;
    final String email = auth is Authenticated ? auth.user.email ?? '' : '';
    final String? photo = auth is Authenticated ? auth.user.avatarUrl : null;
    return BlocConsumer<AccountCubit, AccountState>(
      listener: _listen,
      builder: (BuildContext context, AccountState state) => switch (state) {
        AccountLoading() => const RqSkeletonPage(),
        AccountLoadFailure(:final String message) => RqErrorState(
            title: message,
            retryLabel: l.retry,
            onRetry: () => context.read<AccountCubit>().load(widget.businessId),
          ),
        AccountReady(:final bool saving, :final bool deleting) => ListView(
            padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: <Widget>[
              Center(child: PersonAvatar(name: state.profile.ownerName, photoUrl: photo, size: 88)),
              const SizedBox(height: AppSpacing.xl),
              RqGroup.form(title: l.accountOwner, children: <Widget>[
                RqField(controller: _name, label: l.accountOwnerName, textInputAction: TextInputAction.next),
                RqField(controller: _nameAr, label: l.accountOwnerNameAr, textDirection: TextDirection.rtl),
              ]),
              const SizedBox(height: AppSpacing.xl),
              RqGroup.form(title: l.accountContact, children: <Widget>[
                RqField(
                  controller: _phone,
                  label: l.accountPhone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                ),
                // The e-mail is how they sign in: shown, not edited here.
                EmailLine(email),
              ]),
              const SizedBox(height: AppSpacing.xl),
              RqButton.primary(
                label: l.saveChanges,
                loading: saving,
                onPressed: deleting
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        context.read<AccountCubit>().save(
                              widget.businessId,
                              ownerName: _name.text.trim(),
                              ownerNameAr: _nameAr.text.trim(),
                              phone: _phone.text.trim(),
                            );
                      },
              ),
              const SizedBox(height: AppSpacing.xxl),
              RqGroup.form(title: l.deleteAccountTitle, children: <Widget>[
                Text(l.deleteAccountBody, style: Theme.of(context).textTheme.bodySmall),
                RqButton.danger(
                  label: deleting ? l.accountDeleting : l.deleteAccountAction,
                  loading: deleting,
                  onPressed: saving ? null : () => _delete(context),
                ),
              ]),
            ],
          ),
      },
    );
  }

  Future<void> _delete(BuildContext context) async {
    final AccountCubit cubit = context.read<AccountCubit>();
    final bool? yes = await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.deleteAccountDialogTitle,
      builder: (_) => const DeleteAccountSheet(),
    );
    if (yes == true) await cubit.deleteAccount();
  }
}

class EmailLine extends StatelessWidget {
  const EmailLine(this.email, {super.key});
  final String email;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(AppLocalizations.of(context)!.authEmail, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(email.isEmpty ? '—' : email, textDirection: TextDirection.ltr, style: AppTextStyles.bodyStrong),
        ]),
      );
}

/// Deleting asks for a typed word, so no slip of a finger can do it.
class DeleteAccountSheet extends StatefulWidget {
  const DeleteAccountSheet({super.key});

  @override
  State<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<DeleteAccountSheet> {
  final TextEditingController _typed = TextEditingController();
  static const String _word = 'delete';

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool sure = _typed.text.trim().toLowerCase() == _word;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l.deleteAccountBody, style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.lg),
        RqField(
            controller: _typed,
            label: l.deleteTypeWord,
            textDirection: TextDirection.ltr,
            onChanged: (_) => setState(() {})),
        const SizedBox(height: AppSpacing.lg),
        RqButton.danger(label: l.deleteAccountAction, onPressed: sure ? () => Navigator.of(context).pop(true) : null),
        const SizedBox(height: AppSpacing.sm),
        RqButton.ghost(label: l.cancel, onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}
