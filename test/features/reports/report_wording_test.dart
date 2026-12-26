import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/l10n/app_localizations_ar.dart';
import 'package:raqimo/l10n/app_localizations_en.dart';

void main() {
  test('received minus spent is called cash left, not profit', () {
    expect(AppLocalizationsEn().cashLeft, 'Cash left');
    expect(AppLocalizationsEn().homeMoneyKept, 'Cash left');
    expect(AppLocalizationsAr().cashLeft, isNot(contains('ربح')));
  });
}
