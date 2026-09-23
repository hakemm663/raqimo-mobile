import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/raqimo_brand_mark.dart';

/// Shared branded shell for the auth screens (sign-in / sign-up / forgot).
///
/// Renders an ambient brand-glow header with the Raqimo lockup and tagline
/// over the app's dark ground, then the screen's title, subtitle and content.
/// Presentation only — hosts whatever form the caller passes in.
class AuthShell extends StatelessWidget {
  const AuthShell({
    required this.title,
    required this.subtitle,
    required this.children,
    this.onBack,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// When set, a back button is shown over the header.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                const _BrandHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: theme.textTheme.displayLarge),
                      const SizedBox(height: 6),
                      Text(subtitle, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 28),
                      ...children,
                    ],
                  ),
                ),
              ],
            ),
            if (onBack != null)
              PositionedDirectional(
                top: 4,
                start: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBack,
                  tooltip: 'Back',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The "or" separator used between the primary CTA and Google sign-in.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        Expanded(child: Divider()),
        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or')),
        Expanded(child: Divider()),
      ],
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 56, bottom: 40),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.2,
          colors: <Color>[
            AppColors.glowBlue.withValues(alpha: isDark ? 0.26 : 0.16),
            AppColors.glowGreen.withValues(alpha: isDark ? 0.10 : 0.07),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.5, 1.0],
        ),
      ),
      child: Column(
        children: <Widget>[
          const RaqimoBrandMark(iconSize: 52, fontSize: 30),
          const SizedBox(height: 14),
          Text(
            'Your Business, Clearly.',
            style: AppTextStyles.title.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
