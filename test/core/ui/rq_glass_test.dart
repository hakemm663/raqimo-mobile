import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(GlassGuard.reset);
  tearDown(GlassGuard.reset);

  const Duration slow = Duration(milliseconds: 40);
  const Duration fast = Duration(milliseconds: 6);

  test('a few slow frames keep the glass', () {
    GlassGuard.record(<Duration>[
      for (int i = 0; i < 600; i++) i % 10 == 0 ? slow : fast,
    ]);
    expect(GlassGuard.solid.value, isFalse);
  });

  test('a phone that keeps dropping frames gets solid surfaces', () {
    GlassGuard.record(List<Duration>.filled(40, slow));
    expect(GlassGuard.solid.value, isTrue);
  });

  testWidgets('high contrast removes the blur', (WidgetTester tester) async {
    Future<void> show({required bool highContrast}) => tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(highContrast: highContrast),
            child: RqGlass(
              radius: BorderRadius.zero,
              builder: (_, __) => const SizedBox(),
            ),
          ),
        );
    await show(highContrast: false);
    expect(find.byType(BackdropFilter), findsOneWidget);
    await show(highContrast: true);
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
