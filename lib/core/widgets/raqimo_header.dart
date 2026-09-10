import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../settings/cubit/locale_cubit.dart';
import '../settings/cubit/theme_cubit.dart';
import 'raqimo_brand_mark.dart';

/// The single, app-wide header used at the top of every screen's body
/// (inside a SafeArea) — one widget so the design never diverges.
///
/// - Home passes no [title] → shows the RAQIMO brand lockup.
/// - Every other screen passes its [title] (e.g. "Invoices", "Analysis",
///   "Raqimo AI") → shows the app-icon chip + that title.
/// - A back button appears automatically when there's somewhere to pop,
///   sitting just before the icon. Override with [showBack].
/// - The theme + language toggles always sit on the right; screen-specific
///   [actions] go just before them.
class RaqimoHeader extends StatelessWidget {
  const RaqimoHeader({
    this.title,
    this.actions = const <Widget>[],
    this.showBack,
    this.showToggles = true,
    super.key,
  });

  final String? title;
  final List<Widget> actions;
  final bool? showBack;
  final bool showToggles;

  @override
  Widget build(BuildContext context) {
    final bool canPop = showBack ?? Navigator.of(context).canPop();

    return Padding(
      padding: EdgeInsets.fromLTRB(canPop ? 4 : 14, 8, 8, 4),
      child: Row(
        children: <Widget>[
          if (canPop)
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).maybePop(),
              visualDensity: VisualDensity.compact,
            ),
          if (title == null)
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: RaqimoBrandMark(),
            )
          else ...<Widget>[
            const _AppIconChip(),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                title!,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const Spacer(),
          ...actions,
          if (showToggles) ...<Widget>[
            const _ThemeToggle(),
            const _LocaleToggle(),
          ],
        ],
      ),
    );
  }
}

/// Just the rounded app-icon chip (no wordmark) — used beside screen titles.
class _AppIconChip extends StatelessWidget {
  const _AppIconChip();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset('assets/brand/raqimo_icon.png',
          width: 28, height: 28, fit: BoxFit.cover),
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
        return IconButton(
          tooltip: 'Toggle theme',
          icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          onPressed: () => context.read<ThemeCubit>().toggle(),
        );
      },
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
        return TextButton(
          onPressed: () => context.read<LocaleCubit>().toggle(),
          child: Text(isArabic ? 'EN' : 'ع'),
        );
      },
    );
  }
}
