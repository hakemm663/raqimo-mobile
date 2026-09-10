import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/settings/cubit/locale_cubit.dart';
import '../../../../core/settings/cubit/theme_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_brand_mark.dart';

/// The dashboard's custom header: the RAQIMO brand lockup with the theme /
/// language toggles on top, then a time-based greeting and business name
/// below. Sits inside the scroll view over an ambient blue→green glow.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  static String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Brand row + toggles
        const Row(
          children: <Widget>[
            RaqimoBrandMark(),
            Spacer(),
            _ThemeToggle(),
            _LocaleToggle(),
          ],
        ),
        const SizedBox(height: 20),
        // Greeting
        Row(
          children: <Widget>[
            Text(
              _greeting(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(width: 6),
            const Text('👋', style: TextStyle(fontSize: 22)),
          ],
        ),
        const SizedBox(height: 2),
        BlocBuilder<BusinessContextCubit, BusinessContextState>(
          builder: (BuildContext context, BusinessContextState state) {
            final String? businessName =
                state is BusinessContextLoaded ? state.businessName : null;
            return Text(
              businessName != null && businessName.isNotEmpty
                  ? "Here's your $businessName summary today"
                  : "Here's your business summary today",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
            );
          },
        ),
      ],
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
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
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
