import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/settings/cubit/locale_cubit.dart';
import '../../../../core/settings/cubit/theme_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/role_label.dart';
import '../cubit/my_profile_cubit.dart';
import '../widgets/person_card.dart';

/// Settings: the person, their business (owner and admins), the look of the
/// app, and signing out. Every row opens a page of its own.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MyProfileCubit>(
        create: (_) => getIt<MyProfileCubit>()..load(),
        child: const _SettingsView(),
      );
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AuthState auth = context.watch<AuthCubit>().state;
    final AppUser? user = auth is Authenticated ? auth.user : null;
    final MyProfileState mine = context.watch<MyProfileCubit>().state;
    final WorkRole? role = mine is MyProfileReady ? mine.profile.roles[getIt<BusinessContextCubit>().businessId] : null;
    final bool manages = role == WorkRole.owner || role == WorkRole.admin;
    final String name =
        mine is MyProfileReady && mine.profile.name.trim().isNotEmpty ? mine.profile.name : user?.displayName ?? '';

    Widget row(IconData icon, Color color, String title, String hint, String path) => RqListRow(
          leading: RqIconTile(icon: icon, color: color),
          title: title,
          subtitle: hint,
          onTap: () => context.push(path),
        );

    return Scaffold(
      appBar: RqAppBar(title: l.moreSettings),
      body: ListView(
        padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
        children: <Widget>[
          PersonCard(
            name: name,
            email: user?.email ?? '',
            photoUrl: user?.avatarUrl,
            role: role == null ? null : roleLabel(l, role),
            onTap: () => context.push('/account'),
          ),
          if (mine is MyProfileLoading) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            const RqSkeleton(height: 340, radius: 20),
          ] else if (manages) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            RqGroup(title: l.settingsYourBusiness, children: <Widget>[
              row(Icons.storefront_outlined, AppColors.brandBlue, l.menuBusinessProfile, l.settingsBusinessHint,
                  '/business-profile'),
              row(Icons.auto_awesome_outlined, AppColors.brandTeal, l.settingsKnowledge, l.settingsKnowledgeHint,
                  '/settings/knowledge'),
              row(Icons.checklist_rounded, AppColors.positive, l.settingsChecklists, l.settingsChecklistsHint,
                  '/settings/checklists'),
              row(Icons.currency_exchange_rounded, AppColors.brandBlue, l.settingsCurrency, l.settingsCurrencyHint,
                  '/settings/currency'),
              row(Icons.workspace_premium_outlined, AppColors.positive, l.menuSubscription, l.settingsPlanHint,
                  '/subscription'),
            ]),
          ],
          const SizedBox(height: AppSpacing.xl),
          RqGroup(title: l.settingsYou, children: <Widget>[
            row(Icons.person_outline_rounded, AppColors.brandTeal, l.settingsMyDetails, l.settingsMyDetailsHint,
                '/account'),
            row(Icons.shield_outlined, AppColors.brandTeal, l.settingsSecurity, l.settingsSecurityHint,
                '/settings/security'),
            row(Icons.notifications_none_rounded, AppColors.brandBlue, l.notificationsTitle, l.settingsNotifHint,
                '/settings/notifications'),
          ]),
          const SizedBox(height: AppSpacing.xl),
          const _Look(),
          const SizedBox(height: AppSpacing.xl),
          RqGroup(title: l.settingsAbout, children: <Widget>[
            RqListRow(
              leading: const RqIconTile(icon: Icons.verified_user_outlined, color: AppColors.brandBlue),
              title: l.privacyPolicy,
              onTap: () => context.push('/settings/privacy'),
            ),
            const _Version(),
          ]),
          const SizedBox(height: AppSpacing.xl),
          RqButton.secondary(label: l.signOut, icon: Icons.logout_rounded, onPressed: () => _signOut(context)),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AuthCubit auth = context.read<AuthCubit>();
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.signOutTitle,
      message: l.signOutBody,
      confirmLabel: l.signOut,
      cancelLabel: l.cancel,
    );
    if (yes != true) return;
    // The router replaces every page with the sign-in once the session ends.
    await getIt<NotificationsCubit>().unregisterDevice();
    await auth.signOut();
  }
}

/// Theme and language, chosen in place: no menu to open.
class _Look extends StatelessWidget {
  const _Look();

  static const List<ThemeMode> _modes = <ThemeMode>[ThemeMode.dark, ThemeMode.light, ThemeMode.system];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ThemeMode mode = context.watch<ThemeCubit>().state;
    final String language = context.watch<LocaleCubit>().state.languageCode;
    return RqGroup.form(title: l.settingsLook, children: <Widget>[
      RqSegmented(
        segments: <String>[l.themeDark, l.themeLight, l.themeAuto],
        icons: const <IconData>[Icons.dark_mode_outlined, Icons.light_mode_outlined, Icons.brightness_auto_outlined],
        index: _modes.indexOf(mode),
        onChanged: (int i) => context.read<ThemeCubit>().setMode(_modes[i]),
      ),
      RqSegmented(
        segments: const <String>['English', 'العربية'],
        index: language == 'ar' ? 1 : 0,
        onChanged: (int i) => context.read<LocaleCubit>().setLocale(Locale(i == 1 ? 'ar' : 'en')),
      ),
    ]);
  }
}

class _Version extends StatefulWidget {
  const _Version();

  @override
  State<_Version> createState() => _VersionState();
}

class _VersionState extends State<_Version> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
        future: _info,
        builder: (BuildContext context, AsyncSnapshot<PackageInfo> s) => RqListRow(
          leading: const RqIconTile(icon: Icons.info_outline_rounded, color: AppColors.brandTeal),
          title: AppLocalizations.of(context)!.version,
          trailingText: s.hasData ? isolateText('${s.data!.version} (${s.data!.buildNumber})') : null,
          showChevron: false,
        ),
      );
}
