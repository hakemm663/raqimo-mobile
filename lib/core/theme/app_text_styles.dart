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

  static TextStyle _base(TextStyle style) => style.copyWith(fontFamily: fontFamily);

  static TextStyle arabic(TextStyle style) => style.copyWith(fontFamily: arabicFontFamily);

  static final TextStyle displayLarge = _base(
    const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2),
  );
  static final TextStyle headline = _base(
    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25),
  );
  static final TextStyle title = _base(
    const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.3),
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
    const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.15),
  );
}
