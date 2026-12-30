import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/push/notification_route.dart';

void main() {
  test('a customer message opens its chat', () {
    expect(
        notificationRoute(route: 'social', entityId: notificationEntityId(<String, dynamic>{'conversationId': 'c1'})),
        '/messages/c1');
  });

  test('what waits for an answer opens its card', () {
    expect(notificationRoute(route: 'approvals', entityId: 's1'), '/waiting?card=s1');
    expect(notificationRoute(route: 'approvals'), '/waiting');
    final Map<String, dynamic> comment = <String, dynamic>{
      'type': 'social_comment', 'route': 'social-publishing', 'tab': 'comments', 'postId': 'p1', 'commentId': 'c1', //
    };
    expect(
      notificationRoute(
        route: comment['route'] as String,
        entityId: notificationEntityId(comment),
        action: notificationAction(comment),
      ),
      '/posts?tab=comments&comment=c1',
    );
    final Map<String, dynamic> post = <String, dynamic>{
      'type': 'post_failed', 'route': 'social-publishing', 'post_id': 'p1', //
    };
    expect(
      notificationRoute(
          route: 'social-publishing', entityId: notificationEntityId(post), action: notificationAction(post)),
      '/posts?post=p1',
    );
    expect(notificationRoute(route: 'social-publishing', action: 'comments'), '/posts?tab=comments');
    expect(notificationRoute(route: 'social-publishing', action: 'results'), '/posts?tab=results');
    expect(notificationRoute(route: 'workflows', entityId: 'r1'), '/workflows/runs/r1');
    expect(notificationRoute(route: 'workflows'), '/workflows');
    expect(notificationRoute(route: 'purchasing', entityId: 'po1'), '/purchasing/po1');
    expect(notificationRoute(route: 'workflows', entityId: 'r1', isManager: false), '/notifications');
    // A leave request is decided there too, by a manager only.
    expect(
        notificationRoute(route: 'leave', action: 'decide_leave', entityId: 'l1', isManager: true), '/waiting?card=l1');
    expect(notificationRoute(route: 'leave', entityId: 'l1', isManager: false), '/attendance');
    // Raqimo AI names only its card.
    final Map<String, dynamic> ai = <String, dynamic>{'type': 'ai_needs_approval', 'toolCallId': 't1'};
    expect(notificationRoute(route: notificationPage(ai), entityId: notificationEntityId(ai)), '/waiting?card=t1');
  });

  group('notificationRoute — routing table (manager vs employee)', () {
    // route : expected path for a manager, expected path for an employee
    final Map<String, (String, String)> table = <String, (String, String)>{
      'invoices': ('/invoices', '/invoices'),
      'orders': ('/orders', '/orders'),
      'deliveries': ('/deliveries', '/my-deliveries'),
      'tasks': ('/tasks', '/tasks'),
      'projects': ('/projects', '/projects'),
      'leave': ('/attendance/manager', '/attendance'),
      'crm': ('/deals', '/deals'),
      'leads': ('/leads', '/leads'),
      'followups': ('/follow-ups', '/follow-ups'),
      'inventory': ('/stock', '/stock'),
      'purchasing': ('/purchasing', '/purchasing'),
      'pos': ('/pos/review', '/pos/cashier'),
      'ops-orders': ('/orders', '/orders'),
      'proposals': ('/proposals', '/proposals'),
      'expenses': ('/expenses', '/expenses'),
      'budgets': ('/budgets', '/budgets'),
      'billing': ('/subscription', '/notifications'),
      'social': ('/messages', '/messages'),
      'social-publishing': ('/posts', '/posts'),
      'home': ('/home', '/home'),
    };

    table.forEach((String route, (String, String) expected) {
      test('$route → manager ${expected.$1}, employee ${expected.$2}', () {
        expect(notificationRoute(route: route, isManager: true), expected.$1);
        expect(notificationRoute(route: route, isManager: false), expected.$2);
      });
    });
  });

  test('an order notification opens that order', () {
    expect(notificationRoute(route: 'orders', entityId: 'o1'), '/orders/o1');
  });

  group('notificationRoute — invoice id', () {
    test('invoices route with an id opens the record', () {
      expect(
        notificationRoute(route: 'invoices', invoiceId: 'abc-123'),
        '/invoice/abc-123',
      );
    });

    test('invoices route with an empty id opens the list', () {
      expect(notificationRoute(route: 'invoices', invoiceId: ''), '/invoices');
    });

    test('no route but an invoice id (legacy payload) opens the record', () {
      expect(notificationRoute(invoiceId: 'xyz'), '/invoice/xyz');
    });

    test('a full UUID id is preserved', () {
      const String id = 'f47ac10b-58cc-4372-a567-0e02b2c3d479';
      expect(notificationRoute(route: 'invoices', invoiceId: id), '/invoice/$id');
    });
  });

  group('notificationRoute — unknown / missing', () {
    test('an unknown route with no id opens the inbox', () {
      expect(notificationRoute(route: 'martians'), '/notifications');
    });

    test('an unknown route with an invoice id still opens the record', () {
      expect(notificationRoute(route: 'martians', invoiceId: 'i1'), '/invoice/i1');
    });

    test('nothing at all opens the inbox', () {
      expect(notificationRoute(), '/notifications');
    });
  });

  group('currentUserIsManager cache', () {
    tearDown(() => setCurrentUserIsManager(true));

    test('defaults to manager and can be flipped', () {
      expect(currentUserIsManager, isTrue);
      setCurrentUserIsManager(false);
      expect(currentUserIsManager, isFalse);
    });
  });
}
