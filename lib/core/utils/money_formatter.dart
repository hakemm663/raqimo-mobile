import 'package:intl/intl.dart';

/// Formats money the way the mockups show it: "EGP 42,850" — currency
/// code prefix, grouped thousands, Western digits, no decimals for whole
/// amounts.
///
/// The number is formatted with a fixed `en_US` pattern (not the device
/// locale) so grouping and digits are deterministic and always Western,
/// matching the app's ar-EG money convention, while the currency code
/// stays a prefix (an `ar_EG` currency format would move it to the end).
String formatMoney(double amount, {String currencyCode = 'EGP'}) {
  final bool whole = amount.truncateToDouble() == amount;
  final NumberFormat format = NumberFormat(whole ? '#,##0' : '#,##0.00', 'en_US');
  return '$currencyCode ${format.format(amount)}';
}

/// Formats a percentage change with an explicit sign, e.g. "+18.4%".
String formatChangePct(double pct) {
  final String sign = pct >= 0 ? '+' : '';
  return '$sign${pct.toStringAsFixed(1)}%';
}
