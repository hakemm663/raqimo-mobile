import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/notifications/domain/attention_text.dart';

void main() {
  // Date symbols for the locales formatDate uses (the app initialises these via
  // flutter_localizations; a bare unit test must do it itself).
  setUpAll(() async => initializeDateFormatting());
  // The formatters read a global number-language flag; reset it per test.
  tearDown(() => setNumberLanguage('en'));

  group('humanizeAttentionText — English', () {
    setUp(() => setNumberLanguage('en'));

    test('rewrites an amount and an ISO date, leaves the words', () {
      final String out = humanizeAttentionText('Collect 1,250.00 EGP due 2026-12-20');
      expect(out, contains(formatMoney(1250, currencyCode: 'EGP'))); // "EGP 1,250"
      expect(out, contains(formatDate(DateTime(2026, 12, 20)))); // "Dec 20, 2026"
      expect(out, startsWith('Collect '));
      expect(out, contains(' due '));
      // The raw server forms are gone.
      expect(out, isNot(contains('1,250.00 EGP')));
      expect(out, isNot(contains('2026-12-20')));
    });

    test('two amounts in one sentence are both rewritten', () {
      final String out = humanizeAttentionText('Pay 450.00 EGP now and 1,250.00 USD later');
      expect(out, contains(formatMoney(450, currencyCode: 'EGP')));
      expect(out, contains(formatMoney(1250, currencyCode: 'USD')));
      expect(out, isNot(contains('450.00 EGP')));
      expect(out, isNot(contains('1,250.00 USD')));
    });

    test('code-first amount with no decimals is rewritten', () {
      // "EGP 66650" is the form the backend uses in some sentences.
      final String out = humanizeAttentionText('Cash flow is EGP 66650 this week');
      expect(out, contains(formatMoney(66650, currencyCode: 'EGP'))); // "EGP 66,650"
      expect(out, isNot(contains('EGP 66650')));
    });

    test('code-first amount with decimals is rewritten to app style', () {
      // Input has no thousands separator; the app form adds one.
      final String out = humanizeAttentionText('Owed USD 1250.50 total');
      expect(out, contains(formatMoney(1250.5, currencyCode: 'USD'))); // "USD 1,250.50"
      expect(out, isNot(contains('USD 1250.50')));
    });

    test('a 3-letter word that is not a currency is left alone', () {
      const String s = 'VAT 14 applies and HR 3 approved';
      expect(humanizeAttentionText(s), s);
    });

    test('an invoice number is left unchanged', () {
      const String s = 'Invoice INV-2026-0059 is overdue';
      expect(humanizeAttentionText(s), s);
    });

    test('a phone number is left unchanged', () {
      const String s = 'Call the customer on +20 100 123 4567';
      expect(humanizeAttentionText(s), s);
    });
  });

  group('humanizeAttentionText — Arabic', () {
    setUp(() => setNumberLanguage('ar'));

    test('amount becomes Arabic digits + ج.م and the date is localised', () {
      final String out = humanizeAttentionText('حصّل 1,250.00 EGP قبل 2026-12-20');
      // Arabic money mark and Arabic digits appear; the raw forms are gone.
      expect(out, contains('ج.م'));
      expect(out, contains('0')); // Arabic-Indic zero from the localised date
      expect(out, isNot(contains('EGP')));
      expect(out, isNot(contains('1,250.00')));
      expect(out, isNot(contains('2026-12-20')));
      // The Arabic words are untouched.
      expect(out, contains('حصّل'));
      expect(out, contains('قبل'));
    });

    test('an invoice code keeps its Latin digits in Arabic too', () {
      final String out = humanizeAttentionText('الفاتورة INV-2026-0059 متأخرة');
      expect(out, contains('INV-2026-0059'));
    });
  });
}
