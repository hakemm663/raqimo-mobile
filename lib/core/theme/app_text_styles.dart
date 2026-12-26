import 'package:flutter/material.dart';

/// Centralized typography. Latin text uses Plus Jakarta Sans and Arabic
/// uses Cairo — the exact pairing the web app uses (its CSS:
/// `font-family: 'Plus Jakarta Sans', 'Cairo', system-ui, ...`) — apply
/// [arabic] wherever the active locale is 'ar'.
///
/// Fonts are bundled (see pubspec `flutter.fonts`), not fetched at runtime, so
/// text renders on the first frame with no network round-trip or flash.
abstract final class AppTextStyles {
  static const String fontFamily = 'Plus Jakarta Sans';
  static const String arabicFontFamily = 'Cairo';

  /// Latin first, Arabic (Cairo) as the fallback so a default-styled widget
  /// showing Arabic never renders tofu — Plus Jakarta Sans has no Arabic
  /// glyphs, Cairo covers them.
  static const List<String> fontFallback = <String>[arabicFontFamily];

  // letterSpacing is pinned to 0 on every style: Material's default typography
  // adds positive tracking that makes our text read thin and wide.
  static TextStyle _base(TextStyle style) => style.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        letterSpacing: 0,
      );

  static TextStyle arabic(TextStyle style) => style.copyWith(
        fontFamily: arabicFontFamily,
        fontFamilyFallback: const <String>[fontFamily],
        letterSpacing: 0,
      );

  static final TextStyle displayLarge = _base(
    const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2),
  );
  static final TextStyle headline = _base(
    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25),
  );
  static final TextStyle title = _base(
    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
  );
  static final TextStyle body = _base(
    const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.4),
  );
  static final TextStyle bodyStrong = _base(
    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
  );
  static final TextStyle caption = _base(
    const TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.35),
  );
  static final TextStyle metricValue = _base(
    const TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.15,
      fontFeatures: _tabular,
    ),
  );

  /// Inline money / numeric style — tabular figures so digits align in columns
  /// and numbers never jitter while counting up.
  static final TextStyle money = _base(
    const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.4,
      fontFeatures: _tabular,
    ),
  );

  /// Monospaced-digit feature list reused by numeric styles.
  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];
}
