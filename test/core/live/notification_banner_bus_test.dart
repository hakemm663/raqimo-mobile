import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/live/notification_banner.dart';

NotificationBanner _b(String id) => NotificationBanner(
      id: id,
      type: 'payment_received',
      titleEn: 'Paid',
      titleAr: 'دُفعت',
      bodyEn: '',
      bodyAr: '',
    );

void main() {
  test('a new id is shown once and emitted', () async {
    final NotificationBannerBus bus = NotificationBannerBus();
    final List<String> seen = <String>[];
    bus.stream.listen((NotificationBanner b) => seen.add(b.id));

    expect(bus.show(_b('n1')), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(seen, <String>['n1']);
  });

  test('the same id (push + Realtime) is ignored the second time', () async {
    final NotificationBannerBus bus = NotificationBannerBus();
    final List<String> seen = <String>[];
    bus.stream.listen((NotificationBanner b) => seen.add(b.id));

    expect(bus.show(_b('dup')), isTrue);
    expect(bus.show(_b('dup')), isFalse); // duplicate
    expect(bus.alreadyShown('dup'), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(seen, <String>['dup']); // only once
  });
}
