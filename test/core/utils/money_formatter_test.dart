import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/utils/money_formatter.dart';

void main() {
  group('formatMoney', () {
    test('groups thousands with Western digits and a code prefix', () {
      expect(formatMoney(42850), 'EGP 42,850');
      expect(formatMoney(1000000), 'EGP 1,000,000');
    });

    test('shows 2 decimals only for fractional amounts', () {
      expect(formatMoney(1234.5), 'EGP 1,234.50');
      expect(formatMoney(1234), 'EGP 1,234');
    });

    test('respects the currency code', () {
      expect(formatMoney(500, currencyCode: 'SAR'), 'SAR 500');
    });

    test('keeps the code as a prefix for negatives', () {
      expect(formatMoney(-100), 'EGP -100');
    });
  });

  group('formatChangePct', () {
    test('adds an explicit sign', () {
      expect(formatChangePct(18.4), '+18.4%');
      expect(formatChangePct(-3.2), '-3.2%');
    });
  });
}
