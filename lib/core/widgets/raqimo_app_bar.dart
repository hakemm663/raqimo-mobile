import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../settings/cubit/locale_cubit.dart';
import '../settings/cubit/theme_cubit.dart';

/// Standard app bar: contextual back button (only when there's somewhere
/// to go back to), a dark/light toggle, and an EN/AR toggle. Used on
/// every screen so the two toggles are always reachable, per spec.
class RaqimoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RaqimoAppBar({this.title, this.actions = const <Widget>[], super.key});

  final String? title;

  /// Extra actions specific to a screen, placed before the two toggles.
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    return AppBar(
      automaticallyImplyLeading: false,
      leading: canPop
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            )
          : null,
      titleSpacing: 0,
      title: title == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/brand/raqimo_icon.png',
                      width: 26, height: 26, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(title!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
      actions: <Widget>[
        ...actions,
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (BuildContext context, ThemeMode mode) {
            final bool isDark = mode == ThemeMode.dark ||
                (mode == ThemeMode.system &&
                    MediaQuery.platformBrightnessOf(context) == Brightness.dark);
            return IconButton(
              tooltip: 'Toggle theme',
              icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              onPressed: () => context.read<ThemeCubit>().toggle(),
            );
          },
        ),
        BlocBuilder<LocaleCubit, Locale>(
          builder: (BuildContext context, Locale locale) {
            final bool isArabic = locale.languageCode == 'ar';
            return TextButton(
              onPressed: () => context.read<LocaleCubit>().toggle(),
              child: Text(isArabic ? 'EN' : 'ع'),
            );
          },
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
