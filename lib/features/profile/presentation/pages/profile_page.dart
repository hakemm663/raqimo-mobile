import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/business/business_context.dart';
import '../../../notifications/presentation/pages/notification_settings_page.dart';
import 'privacy_policy_page.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/settings/cubit/locale_cubit.dart';
import '../../../../core/settings/cubit/theme_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../business_profile/domain/entities/business_profile.dart';
import '../../../business_profile/presentation/cubit/business_profile_cubit.dart';
import '../../../business_profile/presentation/cubit/business_profile_state.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';
import '../../../../l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final String businessId = getIt<BusinessContextCubit>().businessId ?? '';
    return BlocProvider<BusinessProfileCubit>(
      create: (_) => getIt<BusinessProfileCubit>()..load(businessId),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      // Pushed via root navigator — no brand cluster, just back + title.
      appBar: RaqimoAppBar(title: l.profileTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            16, 4, 16, RaqimoBottomNavBar.listClearance(context)),
        children: <Widget>[
          const _UserHeaderCard(),
          const SizedBox(height: 24),
          SectionCard(
            title: l.sectionAccountTitle,
            icon: Icons.manage_accounts_outlined,
            childrenPadding: EdgeInsets.zero,
            children: <Widget>[
              _NavTile(
                icon: Icons.badge_outlined,
                color: AppColors.brand,
                title: l.accountAndSecurity,
                subtitle: l.accountAndSecuritySubtitle,
                onTap: () => context.push('/account'),
              ),
              const Divider(height: 1, indent: 60),
              _NavTile(
                icon: Icons.notifications_outlined,
                color: AppColors.info,
                title: l.notificationsTitle,
                subtitle: l.profileNotificationsSubtitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationSettingsPage(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: l.sectionAppearance,
            icon: Icons.palette_outlined,
            childrenPadding: const EdgeInsets.symmetric(vertical: 4),
            children: const <Widget>[_ThemeTile(), _LocaleTile()],
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: l.sectionAppInfo,
            icon: Icons.info_outline,
            childrenPadding: const EdgeInsets.symmetric(vertical: 4),
            children: <Widget>[
              const _AppVersionTile(),
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: Text(l.privacyPolicy),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacyPolicyPage(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.negative,
              side: const BorderSide(color: AppColors.negative),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout),
            label: Text(l.signOut),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AuthCubit authCubit = context.read<AuthCubit>();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: Text(l.signOutTitle),
        content: Text(l.signOutBody),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: Text(l.signOut),
          ),
        ],
      ),
    );
    if (ok == true) {
      // Profile is a go_router route, so signing out flips auth state and the
      // redirect replaces the whole stack with /sign-in.
      await getIt<NotificationsCubit>().unregisterDevice();
      await authCubit.signOut();
    }
  }
}

/// Premium identity card: business logo (falls back to a gradient monogram),
/// owner name and the signed-in email — all from real data.
class _UserHeaderCard extends StatelessWidget {
  const _UserHeaderCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Session identity via AuthCubit (state observation) — not the auth SDK.
    final AuthState authState = context.watch<AuthCubit>().state;
    final AppUser? user = authState is Authenticated ? authState.user : null;
    final String email = user?.email ?? '';
    final String sessionName = user?.displayName ?? '';

    return BlocBuilder<BusinessProfileCubit, BusinessProfileState>(
      builder: (BuildContext context, BusinessProfileState state) {
        final BusinessProfile? profile =
            state is BusinessProfileReady ? state.profile : null;
        final String ownerName = (profile?.ownerName.isNotEmpty ?? false)
            ? profile!.ownerName
            : sessionName;
        final String title = ownerName.isNotEmpty
            ? ownerName
            : (email.isNotEmpty ? email : l.profileYou);
        final String subtitle =
            ownerName.isNotEmpty && email.isNotEmpty ? email : l.businessOwner;
        final String initialSource = title;
        final String initial = initialSource.isNotEmpty
            ? initialSource.characters.first.toUpperCase()
            : '?';

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                AppColors.brandBlue.withValues(alpha: 0.16),
                AppColors.brandTeal.withValues(alpha: 0.10),
                AppColors.positive.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.brand.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: <Widget>[
              _Avatar(logoUrl: profile?.logoUrl, initial: initial),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.positive.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.verified_outlined,
                              size: 13, color: AppColors.positive),
                          const SizedBox(width: 5),
                          Text(l.ownerBadge,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.positive,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.logoUrl, required this.initial});
  final String? logoUrl;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final bool hasLogo = logoUrl != null && logoUrl!.isNotEmpty;
    return Container(
      width: 60,
      height: 60,
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: AppColors.heroGradient),
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: hasLogo ? _logo(logoUrl!, initial, context) : _monogram(initial),
      ),
    );
  }

  Widget _logo(String url, String initial, BuildContext context) {
    if (url.toLowerCase().endsWith('.svg')) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: SvgPicture.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _monogram(initial),
        ),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => _monogram(initial),
    );
  }

  Widget _monogram(String initial) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: AppColors.heroGradient),
        ),
        child: Center(
          child: Text(
            initial,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (BuildContext context, ThemeMode mode) => ListTile(
        leading:
            Icon(mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
        title: Text(l.themeLabel),
        trailing: DropdownButton<ThemeMode>(
          value: mode,
          underline: const SizedBox.shrink(),
          items: <DropdownMenuItem<ThemeMode>>[
            DropdownMenuItem<ThemeMode>(
                value: ThemeMode.system, child: Text(l.themeSystem)),
            DropdownMenuItem<ThemeMode>(
                value: ThemeMode.light, child: Text(l.themeLight)),
            DropdownMenuItem<ThemeMode>(
                value: ThemeMode.dark, child: Text(l.themeDark)),
          ],
          onChanged: (ThemeMode? m) {
            if (m != null) context.read<ThemeCubit>().setMode(m);
          },
        ),
      ),
    );
  }
}

class _LocaleTile extends StatelessWidget {
  const _LocaleTile();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (BuildContext context, Locale locale) => ListTile(
        leading: const Icon(Icons.language),
        title: Text(l.languageLabel),
        trailing: DropdownButton<String>(
          value: locale.languageCode,
          underline: const SizedBox.shrink(),
          items: const <DropdownMenuItem<String>>[
            DropdownMenuItem<String>(value: 'en', child: Text('English')),
            DropdownMenuItem<String>(value: 'ar', child: Text('العربية')),
          ],
          onChanged: (String? code) {
            if (code != null) {
              context.read<LocaleCubit>().setLocale(Locale(code));
            }
          },
        ),
      ),
    );
  }
}

/// Reads the real app version + build number from the native platform via
/// [PackageInfo]. Displays "—" until the future resolves (usually < 1 frame).
class _AppVersionTile extends StatelessWidget {
  const _AppVersionTile();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (BuildContext context, AsyncSnapshot<PackageInfo> snap) {
        final String label = snap.hasData
            ? '${snap.data!.version}+${snap.data!.buildNumber}'
            : '—';
        return ListTile(
          leading: const Icon(Icons.tag_outlined),
          title: Text(l.version),
          trailing: Text(label, style: const TextStyle(color: AppColors.brand)),
        );
      },
    );
  }
}
