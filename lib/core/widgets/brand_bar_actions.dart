import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../settings/cubit/locale_cubit.dart';
import '../settings/cubit/theme_cubit.dart';
import '../theme/app_colors.dart';

/// The top-bar action controls — theme toggle, notifications and EN/AR toggle —
/// each in its OWN round brand-gradient chip (mirroring the bottom nav bar),
/// evenly spaced. Shared (CLAUDE.md §2) so [RaqimoAppBar] and [RaqimoHeader]
/// stay identical.
class BrandBarActions extends StatelessWidget {
  const BrandBarActions({super.key});

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _ThemeToggle(),
        SizedBox(width: _gap),
        _NotificationButton(),
        SizedBox(width: _gap),
        _LocaleToggle(),
      ],
    );
  }
}

/// A single round gradient chip that frames one app-bar control.
///
/// Used by [BrandBarActions] for the theme/notifications/language toggles, and
/// available to any screen that needs an additional app-bar icon action to match
/// the same visual style (D3 — app-bar icon consistency).
class AppBarActionChip extends StatelessWidget {
  const AppBarActionChip({required this.child, this.onTap, this.tooltip, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;

  static const double _size = 42;
  static final BorderRadius _radius = BorderRadius.circular(13);

  @override
  Widget build(BuildContext context) {
    final Widget chip = Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: _radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.heroGradient[0].withValues(alpha: 0.38),
            AppColors.heroGradient[2].withValues(alpha: 0.38),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: child,
    );

    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: _radius,
          onTap: onTap,
          child: chip,
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (BuildContext context, ThemeMode mode) {
        final bool isDark = mode == ThemeMode.dark ||
            (mode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark);
        return AppBarActionChip(
          tooltip: 'Toggle theme',
          onTap: () => context.read<ThemeCubit>().toggle(),
          child: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            size: 20,
          ),
        );
      },
    );
  }
}

/// Notifications entry point. No inbox screen exists yet, so it confirms the
/// empty state rather than being a dead button.
class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    final int unread = context.select<NotificationsCubit, int>((NotificationsCubit c) => c.state.unread);
    return AppBarActionChip(
      tooltip: AppLocalizations.of(context)!.tooltipNotifications,
      onTap: () => context.push('/notifications'),
      child: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 9 ? '9+' : '$unread'),
        child: Icon(unread > 0 ? Icons.notifications_active_outlined : Icons.notifications_none_rounded, size: 20),
      ),
    );
  }
}

class _LocaleToggle extends StatelessWidget {
  const _LocaleToggle();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (BuildContext context, Locale locale) {
        final bool isArabic = locale.languageCode == 'ar';
        return AppBarActionChip(
          tooltip: 'Toggle language',
          onTap: () => context.read<LocaleCubit>().toggle(),
          child: Text(
            isArabic ? 'EN' : 'AR',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        );
      },
    );
  }
}
