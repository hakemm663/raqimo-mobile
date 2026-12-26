/// Password policy shared by sign-up and password-reset, mirroring the
/// Raqimo web app's signup rules (app.raqmio.com) and Supabase Auth's
/// configured minimum. Pure/deterministic so it can be unit-tested and
/// reused by any presentation layer without duplication (see CLAUDE.md
/// "Shared Code").
class PasswordRule {
  final bool Function(String) test;
  const PasswordRule(this.test);
}

abstract final class PasswordRules {
  static const int minLength = 8;

  /// The rule set, in display order: length, lowercase, uppercase, digit, symbol. Each entry renders as one line in the
  /// live checklist (green tick when satisfied, muted otherwise).
  static final List<PasswordRule> all = <PasswordRule>[
    PasswordRule((String p) => p.length >= minLength),
    PasswordRule((String p) => RegExp(r'[a-z]').hasMatch(p)),
    PasswordRule((String p) => RegExp(r'[A-Z]').hasMatch(p)),
    PasswordRule((String p) => RegExp(r'[0-9]').hasMatch(p)),
    PasswordRule((String p) => RegExp(r'[^A-Za-z0-9]').hasMatch(p)),
  ];

  /// True only when every rule passes.
  static bool isValid(String password) => all.every((PasswordRule r) => r.test(password));

  /// Count of satisfied rules — drives the strength meter (0..all.length).
  static int satisfiedCount(String password) =>
      all.where((PasswordRule r) => r.test(password)).length;
}
