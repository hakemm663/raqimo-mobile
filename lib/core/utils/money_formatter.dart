import 'package:intl/intl.dart';

/// The language amounts are written in. Set once by the app when the language
/// changes. This is deliberately not `Intl.defaultLocale`: that would also put
/// Arabic digits in dates that are sent to the backend.
bool _arabic = false;

void setNumberLanguage(String languageCode) => _arabic = languageCode == 'ar';

/// Raqimo writes Western digits in both languages, as the web does.
const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

// Unicode isolates: keep a number or Latin text in its own direction inside a
// sentence of the other direction.
const String _ltrStart = '\u2066';
const String _rtlStart = '\u2067';
const String _autoStart = '\u2068';
const String _isolateEnd = '\u2069';

/// "EGP 42,850" in English, "42,850 ج.م" in Arabic. No decimals for whole
/// amounts; a minus always sits in front of the number.
String formatMoney(double amount, {String currencyCode = 'EGP'}) {
  final bool whole = amount.truncateToDouble() == amount;
  final String number = NumberFormat(whole ? '#,##0' : '#,##0.00', 'en_US').format(amount.abs());
  final String sign = amount < 0 ? '-' : '';
  if (!_arabic) return '$sign$currencyCode $number';
  final String currency = currencyCode == 'EGP' ? 'ج.م' : currencyCode;
  return '$_rtlStart$_ltrStart$sign$number$_isolateEnd'
      ' $currency$_isolateEnd';
}

String _date(DateTime date, {required String en, required String ar}) =>
    _arabic ? _western(DateFormat(ar, 'ar').format(date)) : DateFormat(en, 'en').format(date);

/// "Dec 1, 2026" in English, "1 ديسمبر 2026" in Arabic.
String formatDate(DateTime date) => _date(date, en: 'MMM d, y', ar: 'd MMMM y');

/// "Dec 1" / "1 ديسمبر".
String formatDayMonth(DateTime date) => _date(date, en: 'MMM d', ar: 'd MMMM');

/// "December 2026" / "ديسمبر 2026".
String formatMonth(DateTime date) => _date(date, en: 'MMMM y', ar: 'MMMM y');

/// "Dec" / "ديس" — abbreviated month only, used on chart axes.
String formatMonthAbbr(DateTime date) => _date(date, en: 'MMM', ar: 'MMM');

/// "Thursday" / "الخميس".
String formatWeekday(DateTime date) => _date(date, en: 'EEEE', ar: 'EEEE');

/// "Mon"; Arabic has no short form that people read, so the full name.
String formatWeekdayShort(DateTime date) => _date(date, en: 'E', ar: 'EEEE');

/// "6:34 PM" / "6:34 م".
String formatTime(DateTime date) => '${DateFormat('h:mm', 'en').format(date)} '
    '${DateFormat('a', _arabic ? 'ar' : 'en').format(date)}';

/// The server's wall-clock "18:30" as people read it: "6:30 PM".
String formatClock(String hhmm) {
  final List<int?> p = hhmm.split(':').map(int.tryParse).toList();
  return p.length < 2 || p[0] == null || p[1] == null ? hhmm : formatTime(DateTime(2000, 1, 1, p[0]!, p[1]!));
}

/// "Dec 1, 2026 · 6:34 PM".
String formatDateTime(DateTime date) => '${formatDate(date)} · ${formatTime(date)}';

/// "-1,234.50" without a currency and always with piasters, for tables. It reads
/// left to right, also in Arabic.
String moneyDigits(double amount) => '$_ltrStart${NumberFormat('#,##0.00', 'en_US').format(amount)}$_isolateEnd';

/// "182 KB" or "1.4 MB".
String formatFileSize(int bytes) => bytes < 1000 * 1000
    ? '$_ltrStart${(bytes / 1000).ceil()} KB$_isolateEnd'
    : '$_ltrStart${(bytes / 1000 / 1000).toStringAsFixed(1)} MB$_isolateEnd';

/// A count or a quantity: "1,250", "2.5".
String formatNumber(num value) => NumberFormat('#,##0.##', 'en_US').format(value);

/// For a chart axis: "15K" / "15 ألف".
String formatCompact(num value) {
  final String s = NumberFormat.compact(locale: 'en_US').format(value);
  if (!_arabic) return s;
  return s.replaceFirst('K', ' ألف').replaceFirst('M', ' مليون').replaceFirst('B', ' مليار');
}

/// "28%". [value] is already a percentage, not a fraction.
String formatPercent(num value) =>
    _arabic ? '$_ltrStart${formatNumber(value)}%$_isolateEnd' : '${formatNumber(value)}%';

/// For a sentence that contains numbers, ours or the server's.
String localDigits(String text) => _western(text);

/// Wraps data written by people (a name, an address, a code) so its own
/// direction decides its order: "55 Nasr Road" stays "55 Nasr Road" in Arabic.
String isolateText(String text) => '$_autoStart$text$_isolateEnd';

/// Dates in Arabic, and some server texts, arrive with ٠١٢…: write them 012….
String _western(String s) => s.replaceAllMapped(RegExp('[٠-٩]'), (Match m) => '${_arabicDigits.indexOf(m[0]!)}');

/// Formats a percentage change with an explicit sign, e.g. "+18.4%".
String formatChangePct(double pct) {
  final String sign = pct >= 0 ? '+' : '';
  final String text = '$sign${pct.toStringAsFixed(1)}%';
  return _arabic ? '$_ltrStart$text$_isolateEnd' : text;
}
