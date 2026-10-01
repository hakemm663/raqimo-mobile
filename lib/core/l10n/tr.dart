import 'package:flutter/widgets.dart';

/// Inline bilingual copy for screens: `context.tr('Paid', 'مدفوعة')`.
/// Keeps English and Arabic side by side so neither language falls behind.
extension Tr on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String en, String ar) => isArabic ? ar : en;
}
