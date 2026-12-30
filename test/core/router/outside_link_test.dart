import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/router/outside_link.dart';

void main() {
  String? page(String link, {bool isManager = true}) => pageForLink(Uri.parse(link), isManager: isManager);

  test('an address of the website opens its page in the app', () {
    const String id = '3f2504e0-4f89-41d3-9a0c-0305e82c3301';
    expect(page('https://app.raqmio.com/app/invoices?invoice=$id'), '/invoice/$id');
    expect(page('/app/invoices?invoice=$id'), '/invoice/$id');
    expect(page('https://app.raqmio.com/app/social-inbox'), '/messages');
    expect(page('https://app.raqmio.com/app/social-publishing/'), '/posts');
    expect(page('https://app.raqmio.com/app/ops-deliveries', isManager: false), '/my-deliveries');
    expect(page('https://app.raqmio.com/app'), '/home');
    expect(page('https://app.raqmio.com/app/something-new'), '/home');
  });

  test('nothing else gets in, and an id that is none is not used', () {
    for (final String other in <String>[
      'https://app.raqmio.com/i/token',
      'https://app.raqmio.com/',
      'https://raqmio.com.evil.example/app/invoices',
      'http://app.raqmio.com/app/invoices',
      'evil://app.raqmio.com/app/invoices',
      '/invoice/1',
      '/home',
    ]) {
      expect(page(other), isNull, reason: other);
    }
    expect(page('https://app.raqmio.com/app/invoices?invoice=../expenses/new'), '/invoices');
  });
}
