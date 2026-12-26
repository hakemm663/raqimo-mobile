import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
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

    test('puts the minus in front of the whole amount', () {
      expect(formatMoney(-100), '-EGP 100');
    });
  });

  group('in Arabic', () {
    // Direction marks are invisible; compare what a person reads.
    String seen(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');
    setUpAll(() => initializeDateFormatting('ar'));
    setUp(() => setNumberLanguage('ar'));
    tearDown(() => setNumberLanguage('en'));

    test('money uses Western digits and the local currency name', () {
      expect(seen(formatMoney(42850)), '42,850 ج.م');
      expect(seen(formatMoney(1234.5)), '1,234.50 ج.م');
      expect(seen(formatMoney(500, currencyCode: 'SAR')), '500 SAR');
    });

    test('the minus stays with its number, on its left', () {
      expect(formatMoney(-500), contains('\u2066-500\u2069'));
    });

    test('a date uses one digit style', () {
      expect(formatDate(DateTime(2026, 12, 1)), '1 ديسمبر 2026');
    });

    test('every date form is day first', () {
      final DateTime d = DateTime(2026, 12, 23);
      expect(formatDate(d), '23 ديسمبر 2026');
      expect(formatDayMonth(d), '23 ديسمبر');
      expect(formatMonth(d), 'ديسمبر 2026');
    });

    test('a time keeps Western digits', () {
      expect(formatTime(DateTime(2026, 12, 1, 17, 40)), '5:40 م');
    });

    test('formatMonthAbbr gives abbreviated Arabic month name', () {
      // December 2026 → Arabic abbreviated "ديس" (varies by ICU data, but
      // it must NOT be the same as formatMonth and must not be empty).
      final DateTime d = DateTime(2026, 12, 1);
      final String abbr = formatMonthAbbr(d);
      expect(abbr, isNotEmpty);
      // Must not include the year — chart axis labels show month only.
      expect(abbr.contains('2026'), isFalse);
    });

    test('counts, percentages and chart steps are readable', () {
      expect(formatNumber(1250), '1,250');
      expect(formatNumber(2.5), '2.5');
      expect(seen(formatPercent(28)), '28%');
      expect(formatCompact(15000), '15 ألف');
    });

    test('Arabic digits from the server become Western', () {
      expect(localDigits('٦ صفقة · ٩٠,٠٠٠ ج.م'), '6 صفقة · 90,000 ج.م');
      expect(localDigits('متأخرة ٩ أيام'), 'متأخرة 9 أيام');
    });

    test('codes, phones, times and Latin names stay as written', () {
      for (final String s in <String>[
        'INV-2026-0059',
        '+201001234567',
        'Garlic 5 kg, Grapes 4.5 kg.',
        '12:30',
      ]) {
        expect(localDigits(s), s);
      }
    });
  });

  test('a sentence is unchanged in English', () {
    expect(localDigits('9 days late'), '9 days late');
  });

  group('formatChangePct', () {
    test('adds an explicit sign', () {
      expect(formatChangePct(18.4), '+18.4%');
      expect(formatChangePct(-3.2), '-3.2%');
    });
  });
}
