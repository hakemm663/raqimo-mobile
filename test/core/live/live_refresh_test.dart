import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/live/live_bus.dart';
import 'package:raqimo/core/live/live_refresh.dart';

void main() {
  testWidgets('fires once for a burst on a watched route, ignores others',
      (WidgetTester tester) async {
    final LiveBus bus = LiveBus();
    int calls = 0;

    await tester.pumpWidget(LiveRefresh(
      bus: bus,
      routes: const <String>{'home', 'invoices'},
      window: const Duration(milliseconds: 100),
      onNews: () => calls++,
      child: const SizedBox(),
    ));

    // A burst of three on watched routes collapses into one callback.
    bus.publish('invoices', <String>['a']);
    bus.publish('home', <String>['b']);
    bus.publish('invoices', <String>['c']);
    // An event on an unwatched route must not trigger anything.
    bus.publish('deliveries', <String>['d']);

    await tester.pump(const Duration(milliseconds: 150));
    expect(calls, 1);

    // A later event fires again.
    bus.publish('home', <String>['e']);
    await tester.pump(const Duration(milliseconds: 150));
    expect(calls, 2);

    bus.dispose();
  });

  testWidgets('an unwatched-only burst never fires', (WidgetTester tester) async {
    final LiveBus bus = LiveBus();
    int calls = 0;
    await tester.pumpWidget(LiveRefresh(
      bus: bus,
      routes: const <String>{'tasks'},
      window: const Duration(milliseconds: 50),
      onNews: () => calls++,
      child: const SizedBox(),
    ));
    bus.publish('crm', <String>['x']);
    bus.publish('orders', <String>['y']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, 0);
    bus.dispose();
  });
}
