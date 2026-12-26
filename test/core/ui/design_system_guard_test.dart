import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the design system: `lib/features` must not introduce NEW raw
/// `Color(0x…)`, `ElevatedButton`, `showDialog` or `showModalBottomSheet`.
/// Feature code uses the Rq components (`core/ui`) and theme tokens instead.
///
/// Existing uses are recorded in [_baseline] as a per-file count. The test
/// fails only when a file's count EXCEEDS its baseline (a new raw usage).
/// Baselines may only shrink — when you remove a usage, lower the number here.
void main() {
  // Patterns are matched as plain substrings, the same way the baseline was
  // counted. Keep in sync when migrating a file off a banned API.
  const Map<String, Map<String, int>> baseline = <String, Map<String, int>>{
    'Color(0x': <String, int>{
      'lib/features/ai_chat/presentation/widgets/chat_bubble.dart': 1,
      'lib/features/auth/presentation/widgets/google_sign_in_button.dart': 1,
      'lib/features/customers/presentation/widgets/customer_tile.dart': 3,
      'lib/features/invoices/presentation/widgets/invoice_tile.dart': 3,
    },
    'BackdropFilter': <String, int>{},
    'ElevatedButton': <String, int>{},
    'showDialog': <String, int>{
      'lib/features/invoices/presentation/widgets/invoice_detail_actions.dart': 2,
      'lib/features/notifications/presentation/pages/notification_settings_page.dart': 1,
      'lib/features/products/presentation/pages/products_page.dart': 1,
      'lib/features/profile/presentation/pages/account_page.dart': 1,
      'lib/features/profile/presentation/pages/profile_page.dart': 1,
    },
    'showModalBottomSheet': <String, int>{},
  };

  int count(String haystack, String needle) {
    int n = 0;
    int i = haystack.indexOf(needle);
    while (i != -1) {
      n++;
      i = haystack.indexOf(needle, i + needle.length);
    }
    return n;
  }

  test('no new banned APIs in lib/features', () {
    final Directory root = Directory('lib/features');
    expect(root.existsSync(), isTrue, reason: 'run from the project root');

    final List<String> violations = <String>[];

    for (final FileSystemEntity entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final String path = entity.path;
      final String src = entity.readAsStringSync();

      baseline.forEach((String pattern, Map<String, int> allowed) {
        final int found = count(src, pattern);
        final int allow = allowed[path] ?? 0;
        if (found > allow) {
          violations.add(
            '$path uses "$pattern" $found time(s); baseline allows $allow. '
            'Use the core/ui component or a theme token instead.',
          );
        }
      });
    }

    expect(
      violations,
      isEmpty,
      reason: 'New raw UI primitives found:\n${violations.join('\n')}',
    );
  });

  // lib/features must use money_formatter.dart helpers (formatDate, formatNumber,
  // etc.) and must NOT call DateFormat or NumberFormat directly — those bypass
  // the Arabic-digit conversion layer.
  const Map<String, Map<String, int>> intlBaseline = <String, Map<String, int>>{
    'DateFormat': <String, int>{},
    'NumberFormat': <String, int>{},
  };

  test('no raw DateFormat / NumberFormat in lib/features', () {
    final Directory root = Directory('lib/features');
    expect(root.existsSync(), isTrue, reason: 'run from the project root');

    final List<String> violations = <String>[];

    for (final FileSystemEntity entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final String path = entity.path;
      final String src = entity.readAsStringSync();

      intlBaseline.forEach((String pattern, Map<String, int> allowed) {
        final int found = count(src, pattern);
        final int allow = allowed[path] ?? 0;
        if (found > allow) {
          violations.add(
            '$path uses "$pattern" $found time(s); baseline allows $allow. '
            'Use money_formatter.dart helpers instead.',
          );
        }
      });
    }

    expect(
      violations,
      isEmpty,
      reason: 'Raw intl formatters found:\n${violations.join('\n')}',
    );
  });
}
