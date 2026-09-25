import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/utils/password_rules.dart';

void main() {
  group('PasswordRules.isValid', () {
    test('accepts a password that meets every rule', () {
      expect(PasswordRules.isValid('Aa1!aaaa'), isTrue);
    });

    test('rejects a password shorter than 8 characters', () {
      expect(PasswordRules.isValid('Aa1!aa'), isFalse);
    });

    test('rejects a password with no uppercase letter', () {
      expect(PasswordRules.isValid('aa1!aaaa'), isFalse);
    });

    test('rejects a password with no lowercase letter', () {
      expect(PasswordRules.isValid('AA1!AAAA'), isFalse);
    });

    test('rejects a password with no number', () {
      expect(PasswordRules.isValid('Aa!aaaaa'), isFalse);
    });

    test('rejects a password with no symbol', () {
      expect(PasswordRules.isValid('Aa1aaaaa'), isFalse);
    });

    test('rejects an empty password', () {
      expect(PasswordRules.isValid(''), isFalse);
    });
  });

  group('PasswordRules.satisfiedCount', () {
    test('is zero for an empty password', () {
      expect(PasswordRules.satisfiedCount(''), 0);
    });

    test('equals the full rule count for a fully valid password', () {
      expect(PasswordRules.satisfiedCount('Aa1!aaaa'), PasswordRules.all.length);
    });

    test('counts only the satisfied rules for a partial password', () {
      // 'abc' → lowercase only (length<8, no upper/number/symbol).
      expect(PasswordRules.satisfiedCount('abc'), 1);
    });
  });
}
