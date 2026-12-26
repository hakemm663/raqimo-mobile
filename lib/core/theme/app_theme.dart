import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import '../ui/rq_sky.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// Light and dark [ThemeData] for Raqimo. Both are first-class — the
/// toggle in Settings must be fully supported, not just the dark theme
/// shown in the marketing mockups.
abstract final class AppTheme {
  static ThemeData get light => _build(brightness: Brightness.light);
  static ThemeData get dark => _build(brightness: Brightness.dark);

  /// The dark theme for a page that lies on [RqSky]: its own background is
  /// clear, so the stars show.
  static final ThemeData darkOnSky = _build(brightness: Brightness.dark).copyWith(scaffoldBackgroundColor: Colors.transparent);

  static ThemeData _build({required Brightness brightness}) {
    final bool isDark = brightness == Brightness.dark;

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.brand,
      onPrimary: Colors.white,
      secondary: AppColors.info,
      onSecondary: Colors.white,
      error: AppColors.negative,
      onError: Colors.white,
      surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      onSurface: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );

    final Color onSurface = colorScheme.onSurface;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final Color inset =
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    // A field edge must be visible against the inset fill — stronger than the
    // soft card hairline, matching RqField.
    final Color fieldBorder = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFF0B1220).withValues(alpha: 0.16);
    final Color scaffoldBg =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    const double rInput = 14;
    OutlineInputBorder inputBorder(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(rInput),
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      // Android 14+ predictive back: as the user drags back, the leaving page
      // animates with the system gesture. Needs
      // android:enableOnBackInvokedCallback="true" in the manifest. iOS/macOS
      // get the Cupertino slide + edge swipe from CupertinoPage itself (see
      // page_transition.dart), so no builder is set for them here.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: RqSkyTransitions(PredictiveBackPageTransitionsBuilder()),
          TargetPlatform.iOS: RqSkyTransitions(CupertinoPageTransitionsBuilder()),
        },
      ),
      // Global default so any text not using a named style still renders in the
      // brand font (bundled), never Roboto/SF. Cairo is the fallback so Arabic
      // glyphs resolve instead of tofu.
      fontFamily: AppTextStyles.fontFamily,
      fontFamilyFallback: AppTextStyles.fontFallback,
      scaffoldBackgroundColor: scaffoldBg,
      // Every slot carries our font + letterSpacing 0 (via AppTextStyles) so no
      // Material default tracking leaks into a not-yet-rebuilt page.
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(color: onSurface),
        displayMedium: AppTextStyles.displayLarge.copyWith(color: onSurface),
        headlineLarge: AppTextStyles.headline.copyWith(color: onSurface),
        headlineMedium: AppTextStyles.headline.copyWith(color: onSurface),
        headlineSmall: AppTextStyles.title.copyWith(color: onSurface),
        titleLarge: AppTextStyles.title.copyWith(color: onSurface, fontSize: 20),
        titleMedium: AppTextStyles.title.copyWith(color: onSurface),
        titleSmall: AppTextStyles.bodyStrong.copyWith(color: onSurface),
        bodyLarge: AppTextStyles.bodyStrong.copyWith(color: onSurface),
        bodyMedium: AppTextStyles.body.copyWith(color: onSurface),
        bodySmall: AppTextStyles.caption.copyWith(color: secondary),
        labelLarge: AppTextStyles.bodyStrong.copyWith(color: onSurface),
        labelMedium: AppTextStyles.caption.copyWith(color: secondary),
        labelSmall: AppTextStyles.caption.copyWith(color: secondary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerColor: border,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      // Chips: selected = brand-teal glass; soft border, never a white outline.
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: AppColors.brandTeal.withValues(alpha: isDark ? 0.18 : 0.12),
        checkmarkColor: AppColors.brandTeal,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: AppTextStyles.caption.copyWith(color: secondary),
        secondaryLabelStyle:
            AppTextStyles.caption.copyWith(color: AppColors.brandTeal),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        foregroundColor: onSurface,
        titleTextStyle: AppTextStyles.title.copyWith(color: onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.brand.withValues(alpha: isDark ? 0.22 : 0.14),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          AppTextStyles.caption.copyWith(fontSize: 11, color: secondary),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: secondary,
        textColor: onSurface,
        tileColor: Colors.transparent,
        titleTextStyle: AppTextStyles.bodyStrong.copyWith(color: onSurface),
        subtitleTextStyle: AppTextStyles.caption.copyWith(color: secondary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll<Color>(Colors.white),
        trackColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> s) =>
            s.contains(WidgetState.selected) ? AppColors.brand : inset),
        trackOutlineColor:
            WidgetStateProperty.resolveWith<Color>((Set<WidgetState> s) =>
                s.contains(WidgetState.selected) ? Colors.transparent : border),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      // Filled = brand action (radius, not a pill); Outlined/Text = soft border,
      // readable label — so a page not yet rebuilt shows no solid blue pill and
      // no white full-weight label.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rInput)),
          textStyle: AppTextStyles.bodyStrong,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rInput)),
          textStyle: AppTextStyles.bodyStrong,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          backgroundColor: surface,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rInput)),
          textStyle: AppTextStyles.bodyStrong,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brand,
          minimumSize: const Size(0, 48),
          textStyle: AppTextStyles.bodyStrong,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
      ),
      // One shared input style — filled inset, visible edge, brand-blue 2px
      // focus ring, inline error.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inset,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTextStyles.body.copyWith(color: secondary),
        labelStyle: AppTextStyles.body.copyWith(color: secondary),
        enabledBorder: inputBorder(fieldBorder),
        border: inputBorder(fieldBorder),
        focusedBorder: inputBorder(AppColors.brandBlue, 2),
        errorBorder: inputBorder(AppColors.negative),
        focusedErrorBorder: inputBorder(AppColors.negative, 2),
      ),
    );
  }
}
