import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/entities/provider_failure.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../profile/presentation/cubit/my_profile_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/role_label.dart';
import '../cubit/security_cubit.dart';
import '../widgets/password_sheet.dart';

/// Password, ways to sign in, other devices and the person's role. Only what
/// the server really does: there is no list of devices to show, and no 2FA.
class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<SecurityCubit>(create: (_) => getIt<SecurityCubit>()),
          BlocProvider<MyProfileCubit>(create: (_) => getIt<MyProfileCubit>()..load()),
        ],
        child: const _SecurityView(),
      );
}

class _SecurityView extends StatelessWidget {
  const _SecurityView();

  void _say(BuildContext context, String text, {bool bad = false}) =>
      RqToast.show(context, text, variant: bad ? RqToastVariant.error : RqToastVariant.success);

  Future<void> _password(BuildContext context, {required bool has}) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SecurityCubit cubit = context.read<SecurityCubit>();
    final bool? done = await RqSheet.show<bool>(
      context: context,
      title: has ? l.secChange : l.secAdd,
      builder: (_) => PasswordSheet(cubit: cubit, hasPassword: has),
    );
    if (done == true && context.mounted) _say(context, l.secDone);
  }

  Future<void> _google(BuildContext context, AppUser user) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SecurityCubit cubit = context.read<SecurityCubit>();
    if (!user.googleLinked) {
      final Either<Failure, bool> r = await cubit.linkGoogle();
      if (!context.mounted) return;
      r.fold(
        (Failure f) => _say(
            context,
            switch (f) {
              NetworkFailure() => failureText(l, f),
              AuthFailure(debugMessage: googleBuildNotTrusted) => l.googleBuildUnknown,
              _ => l.secGoogleFail,
            },
            bad: true),
        (bool linked) {
          if (linked) _say(context, l.googleLinked);
        },
      );
      return;
    }
    // Without a password, Google is the only way in.
    if (!user.hasPassword) return _say(context, l.secUnlinkFirst, bad: true);
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.secUnlinkTitle,
      message: l.secUnlinkBody,
      confirmLabel: l.secUnlink,
      cancelLabel: l.cancel,
    );
    if (yes != true) return;
    final Either<Failure, Unit> r = await cubit.unlinkGoogle();
    if (!context.mounted) return;
    r.fold((Failure f) => _say(context, failureText(l, f), bad: true), (_) => _say(context, l.settingsSaved));
  }

  Future<void> _others(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SecurityCubit cubit = context.read<SecurityCubit>();
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: '${l.secOthers}?',
      message: l.secOthersBody,
      confirmLabel: l.signOut,
      cancelLabel: l.cancel,
    );
    if (yes != true) return;
    final Either<Failure, Unit> r = await cubit.signOutOthers();
    if (!context.mounted) return;
    r.fold((Failure f) => _say(context, failureText(l, f), bad: true), (_) => _say(context, l.secOthersDone));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AuthState auth = context.watch<AuthCubit>().state;
    final AppUser? user = auth is Authenticated ? auth.user : null;
    final SecurityTask task = context.watch<SecurityCubit>().state;
    final bool idle = task == SecurityTask.none;
    final bool has = user?.hasPassword ?? true;
    final MyProfileState mine = context.watch<MyProfileCubit>().state;
    final BusinessContextCubit business = getIt<BusinessContextCubit>();
    final WorkRole? role = mine is MyProfileReady ? mine.profile.roles[business.businessId] : null;
    final BusinessContextState b = business.state;
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    return Scaffold(
      appBar: RqAppBar(title: l.settingsSecurity),
      body: user == null
          ? const SizedBox.shrink()
          : ListView(
              padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
              children: <Widget>[
                RqGroup(title: l.accountSignInMethods, hint: has ? null : l.secAddHint, children: <Widget>[
                  RqListRow(
                    leading: const RqIconTile(icon: Icons.password_rounded, color: AppColors.brandBlue),
                    title: has ? l.secChange : l.secAdd,
                    subtitle: user.email,
                    onTap: idle ? () => _password(context, has: has) : null,
                  ),
                  RqListRow(
                    leading: const _GoogleTile(),
                    title: l.googleLabel,
                    subtitle: user.googleLinked ? l.googleConnected : l.googleNotConnected,
                    showChevron: false,
                    trailing: RqButton.ghost(
                      label: user.googleLinked ? l.secUnlink : l.secLink,
                      size: RqButtonSize.small,
                      expand: false,
                      loading: task == SecurityTask.google,
                      onPressed: idle ? () => _google(context, user) : null,
                    ),
                  ),
                ]),
                gap,
                RqGroup(title: l.secDevices, hint: l.secOthersBody, children: <Widget>[
                  RqListRow(
                    leading: const RqIconTile(icon: Icons.smartphone_rounded, color: AppColors.positive),
                    title: l.secThisDevice,
                    subtitle: l.secSignedIn,
                    showChevron: false,
                    trailing: const Icon(Icons.check_circle_rounded, color: AppColors.positive),
                  ),
                  RqListRow(
                    leading: const RqIconTile(icon: Icons.phonelink_erase_rounded, color: AppColors.warning),
                    title: l.secOthers,
                    showChevron: task != SecurityTask.others,
                    trailing: task == SecurityTask.others
                        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : null,
                    onTap: idle ? () => _others(context) : null,
                  ),
                ]),
                if (role != null) ...<Widget>[
                  gap,
                  RqGroup(title: l.secAccess, children: <Widget>[
                    RqListRow(
                      leading: const RqIconTile(icon: Icons.badge_outlined, color: AppColors.brandTeal),
                      title: roleLabel(l, role),
                      subtitle: b is BusinessContextLoaded ? l.secRoleIn(isolateText(b.businessName)) : null,
                      showChevron: false,
                    ),
                  ]),
                ],
              ],
            ),
    );
  }
}

class _GoogleTile extends StatelessWidget {
  const _GoogleTile();

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: SvgPicture.asset('assets/icons/google-icon.svg', width: 22, height: 22),
      );
}
