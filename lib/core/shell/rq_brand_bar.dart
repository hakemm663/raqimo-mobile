import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../settings/cubit/locale_cubit.dart';
import '../settings/cubit/theme_cubit.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../ui/ui.dart';
import '../utils/money_formatter.dart';
import '../widgets/raqimo_brand_mark.dart';

/// The top bar of every main tab. Without a [title] (Home) it shows the RAQIMO
/// mark; with one, the Raqimo icon and the title. Theme, notifications and
/// language sit at the end in brand containers. [bottom] takes a tab strip.
class RqBrandBar extends StatelessWidget implements PreferredSizeWidget {
  const RqBrandBar({this.title, this.action, this.bottom, super.key});

  final String? title;

  /// The page's own action (add a task), placed before the shared three.
  final Widget? action;
  final PreferredSizeWidget? bottom;

  static const double _height = 64;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // Three buttons share the row with the title, so very large text is capped
    // here (as system bars do); the page below it still grows fully.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        toolbarHeight: _height,
        titleSpacing: AppSpacing.lg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor:
            isDark ? Colors.transparent : AppColors.lightBackground,
        // The brand light belongs to the bar, so content never shows through it.
        // It fades out before the edge, so there is no line under the bar.
        flexibleSpace: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (Rect r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.white, Colors.transparent],
            stops: <double>[0.35, 1],
          ).createShader(r),
          child: const ClipRect(child: RqHeaderGlow()),
        ),
        title: title == null
            ? const RaqimoBrandMark(iconSize: 34, fontSize: 21)
            : Row(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('assets/brand/raqimo_icon.png',
                        width: 34, height: 34, excludeFromSemantics: true),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                      title!,
                      maxLines: 1,
                      style: AppTextStyles.headline.copyWith(
                      fontSize: 20,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    ),
                  ),
                ],
              ),
        actions: <Widget>[
          if (action != null) action!,
          const _ThemeChip(),
          const _NotificationsChip(),
          const _LanguageChip(),
          // 48 dp targets hold 42 dp squares: 13 + 3 keeps the 16 dp margin.
          const SizedBox(width: 13),
        ],
        bottom: bottom,
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqIconChip(
      tooltip: isDark ? l.barLightMode : l.barDarkMode,
      onTap: () => context
          .read<ThemeCubit>()
          .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
      child: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}

class _NotificationsChip extends StatelessWidget {
  const _NotificationsChip();

  @override
  Widget build(BuildContext context) {
    final int unread =
        context.select((NotificationsCubit c) => c.state.unread);
    return RqIconChip(
      tooltip: AppLocalizations.of(context)!.tooltipNotifications,
      onTap: () => context.push('/notifications'),
      child: Badge(
        isLabelVisible: unread > 0,
        backgroundColor: AppColors.negative,
        textColor: Colors.white,
        label: Text(localDigits(unread > 9 ? '9+' : '$unread')),
        child: Icon(unread > 0
            ? Icons.notifications_active_outlined
            : Icons.notifications_none_rounded),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip();

  @override
  Widget build(BuildContext context) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return RqIconChip(
      tooltip: AppLocalizations.of(context)!.barOtherLanguage,
      onTap: () => context
          .read<LocaleCubit>()
          .setLocale(Locale(arabic ? 'en' : 'ar')),
      child: Text(arabic ? 'EN' : 'AR', textScaler: TextScaler.noScaling),
    );
  }
}
