import 'package:intl/intl.dart';

/// Formats money the way the mockups show it: "EGP 42,850" — currency
/// code prefix, grouped thousands, no decimals for whole amounts.
String formatMoney(double amount, {String currencyCode = 'EGP'}) {
  final NumberFormat format = NumberFormat.currency(
    symbol: '$currencyCode ',
    decimalDigits: amount.truncateToDouble() == amount ? 0 : 2,
  );
  return format.format(amount);
}

/// Formats a percentage change with an explicit sign, e.g. "+18.4%".
String formatChangePct(double pct) {
  final String sign = pct >= 0 ? '+' : '';
  return '$sign${pct.toStringAsFixed(1)}%';
}
