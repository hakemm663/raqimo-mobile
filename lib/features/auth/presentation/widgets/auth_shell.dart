import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/raqimo_brand_mark.dart';

/// Shared branded shell for the auth screens (sign-in / sign-up / forgot /
/// otp / reset).
///
/// Edge-to-edge by design: the ambient brand glow is drawn all the way to the
/// physical top edge — behind the status bar / notch — with a transparent
/// status bar, so there is no hard color seam under the notch (point 9). The
/// interactive content is inset below the notch via the status-bar height, not
/// by clipping the background with a SafeArea band.
class AuthShell extends StatelessWidget {
  const AuthShell({
    required this.title,
    required this.subtitle,
    required this.children,
    this.onBack,
    this.errorBanner,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// When set, a back button is shown over the header.
  final VoidCallback? onBack;

  /// Optional banner rendered between the subtitle and the content — used for
  /// server-side errors (e.g. "wrong email or password").
  final Widget? errorBanner;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final double topInset = MediaQuery.paddingOf(context).top;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        // No top SafeArea band here — the header paints behind the status bar.
        body: Stack(
          children: <Widget>[
            ListView(
              padding: EdgeInsets.only(bottom: 32 + bottomInset),
              children: <Widget>[
                _BrandHeader(topInset: topInset),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: theme.textTheme.displayLarge),
                      const SizedBox(height: 6),
                      Text(subtitle, style: theme.textTheme.bodyMedium),
                      if (errorBanner != null) ...<Widget>[
                        const SizedBox(height: 20),
                        errorBanner!,
                      ],
                      const SizedBox(height: 28),
                      ...children,
                    ],
                  ),
                ),
              ],
            ),
            if (onBack != null)
              PositionedDirectional(
                top: topInset + 4,
                start: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBack,
                  tooltip: AppLocalizations.of(context)!.authBack,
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
    return Row(
      children: <Widget>[
        const Expanded(child: Divider()),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(AppLocalizations.of(context)!.authOr)),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Inline red error banner used at the top of a form on a failed submit.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.negative.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.negative.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.error_outline, color: AppColors.negative, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.body.copyWith(color: AppColors.negative.ink(context)),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      // Padding starts from the physical top edge; the notch inset is added
      // to the top so the lockup clears the status bar / camera cutout.
      padding: EdgeInsets.only(top: topInset + 32, bottom: 40),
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
            AppLocalizations.of(context)!.authTagline,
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
