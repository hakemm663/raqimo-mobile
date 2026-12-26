import '../../../core/utils/money_formatter.dart';

/// Rewrites a server-rendered sentence into the app's number style, touching
/// ONLY exact forms and leaving everything else as written:
///   • an amount = a number with exactly two decimals (optionally with thousands
///     separators) followed by a 3-letter currency code, e.g. "1,250.00 EGP" →
///     [formatMoney];
///   • an ISO date "YYYY-MM-DD", e.g. "2026-12-20" → [formatDate];
///   • every remaining plain number → [localDigits] (Arabic digits in Arabic,
///     unchanged in English; codes, phone numbers and links are left alone by
///     localDigits itself).
///
/// Nothing is guessed: invoice numbers (INV-2026-0059), phone numbers (+20…)
/// and anything that does not match a form above stay exactly as they were.
/// Pure domain logic — the only import is money_formatter (intl, no Flutter).
String humanizeAttentionText(String text) {
  String out = text.replaceAllMapped(_money, (Match m) {
    final double value = double.parse('${m[1]!.replaceAll(',', '')}.${m[2]}');
    return formatMoney(value, currencyCode: m[3]!);
  });
  // Code-first form the backend also sends, e.g. "EGP 66650" / "EGP 66,650"
  // (no decimals) and "USD 1,250.50". The code comes before the amount.
  out = out.replaceAllMapped(_moneyCodeFirst, (Match m) {
    final String digits = m[2]!.replaceAll(',', '');
    final String decimals = m[3] ?? '0';
    final double value = double.parse('$digits.$decimals');
    return formatMoney(value, currencyCode: m[1]!);
  });
  out = out.replaceAllMapped(_isoDate, (Match m) {
    final DateTime? d = DateTime.tryParse('${m[1]}-${m[2]}-${m[3]}');
    return d == null ? m[0]! : formatDate(d);
  });
  // Money and date outputs already carry their own digit style (Arabic digits
  // in Arabic), which has no ASCII digits for localDigits to touch again.
  return localDigits(out);
}

/// "450.00 EGP" / "1,250.00 EGP": a number with exactly two decimals, then a
/// space and a 3-letter uppercase currency code.
final RegExp _money = RegExp(r'(\d{1,3}(?:,\d{3})*|\d+)\.(\d{2})\s+([A-Z]{3})\b');

/// "EGP 66650" / "EGP 66,650" / "USD 1,250.50": a currency code, a space, then
/// a number with optional thousands separators and optional (0–2) decimals.
/// The code-first form the backend also emits. The code is matched against an
/// allowlist of currencies Raqimo uses, so ordinary 3-letter words such as
/// "VAT" or "HR N" are never mistaken for money.
final RegExp _moneyCodeFirst = RegExp(
    r'\b(EGP|USD|EUR|GBP|SAR|AED|KWD|QAR|BHD|OMR|JOD)\s+(\d{1,3}(?:,\d{3})*|\d+)(?:\.(\d{1,2}))?\b');

/// A bare ISO date "YYYY-MM-DD", not part of a longer dash-joined code.
final RegExp _isoDate = RegExp(r'(?<![\d-])(\d{4})-(\d{2})-(\d{2})(?![\d-])');
