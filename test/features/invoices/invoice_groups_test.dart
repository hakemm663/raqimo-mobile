import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_groups.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

const String _biz = 'EGP';
final DateTime _today = DateTime(2026, 12, 24);

InvoiceListItem _make({
  required String id,
  required InvoiceStatus status,
  double total = 100,
  double amountPaid = 0,
  DateTime? dueAt,
  DateTime? paidAt,
  String currency = _biz,
}) =>
    InvoiceListItem(
      id: id,
      invoiceNumber: 'INV-$id',
      customerName: 'Customer $id',
      total: total,
      amountPaid: amountPaid,
      currencyCode: currency,
      status: status,
      issuedAt: _today.subtract(const Duration(days: 10)),
      dueAt: dueAt,
      paidAt: paidAt,
    );

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('groupInvoices — exhaustive coverage', () {
    test('every non-void invoice appears in exactly one section', () {
      final List<InvoiceListItem> invoices = <InvoiceListItem>[
        _make(id: '1', status: InvoiceStatus.sent,
            dueAt: _today.subtract(const Duration(days: 3))), // late
        _make(id: '2', status: InvoiceStatus.partial, amountPaid: 20,
            dueAt: _today.add(const Duration(days: 3))), // due soon
        _make(id: '3', status: InvoiceStatus.draft), // draft → needsAction
        _make(id: '4', status: InvoiceStatus.sent,
            dueAt: _today.add(const Duration(days: 15))), // waiting
        _make(id: '5', status: InvoiceStatus.sent), // no due date → waiting
        _make(id: '6', status: InvoiceStatus.paid, amountPaid: 100,
            paidAt: _today.subtract(const Duration(days: 1))), // paid
        _make(id: '7', status: InvoiceStatus.cancelled), // cancelled → paid bucket
        _make(id: '8', status: InvoiceStatus.voided), // excluded
      ];

      final InvoiceGroups g = groupInvoices(invoices, _today, _biz);

      final List<String> covered = <String>[
        ...g.needsAction.map((i) => i.id),
        ...g.waitingForPayment.map((i) => i.id),
        ...g.paid.map((i) => i.id),
      ];

      // Every non-void invoice is covered.
      final List<String> nonVoid = invoices
          .where((i) => i.status != InvoiceStatus.voided)
          .map((i) => i.id)
          .toList();
      expect(covered..sort(), nonVoid..sort());

      // No invoice appears twice.
      expect(covered.toSet().length, covered.length);
    });

    test('late invoice (sent, past due) is in needsAction', () {
      final InvoiceListItem inv = _make(
        id: '1',
        status: InvoiceStatus.sent,
        dueAt: _today.subtract(const Duration(days: 5)),
      );
      final InvoiceGroups g =
          groupInvoices(<InvoiceListItem>[inv], _today, _biz);
      expect(g.needsAction.map((i) => i.id), contains('1'));
      expect(g.waitingForPayment, isEmpty);
      expect(g.paid, isEmpty);
    });

    test('partial invoice due today is NOT late (calendar day boundary)', () {
      final InvoiceListItem inv = _make(
        id: '1',
        status: InvoiceStatus.partial,
        amountPaid: 10,
        dueAt: _today,
      );
      final InvoiceGroups g =
          groupInvoices(<InvoiceListItem>[inv], _today, _biz);
      // due today → 0 days diff → ≤ 7 → needsAction (dueSoon), not late
      expect(g.needsAction.map((i) => i.id), contains('1'));
      expect(g.paid, isEmpty);
    });

    test('draft is in needsAction', () {
      final InvoiceListItem inv =
          _make(id: '1', status: InvoiceStatus.draft);
      final InvoiceGroups g =
          groupInvoices(<InvoiceListItem>[inv], _today, _biz);
      expect(g.needsAction.map((i) => i.id), contains('1'));
    });

    test('draft is NOT counted in totalOwed (isOpen = false)', () {
      final InvoiceListItem inv =
          _make(id: '1', status: InvoiceStatus.draft, total: 500);
      final InvoiceGroups g =
          groupInvoices(<InvoiceListItem>[inv], _today, _biz);
      expect(g.totalOwed, 0);
    });

    test('open invoice with no due date goes to waitingForPayment', () {
      final InvoiceListItem inv =
          _make(id: '1', status: InvoiceStatus.sent); // dueAt = null
      final InvoiceGroups g =
          groupInvoices(<InvoiceListItem>[inv], _today, _biz);
      expect(g.waitingForPayment.map((i) => i.id), contains('1'));
    });

    test('open invoice due in > 7 days goes to waitingForPayment', () {
      final InvoiceListItem inv = _make(
        id: '1',
        status: InvoiceStatus.sent,
        dueAt: _today.add(const Duration(days: 15)),
      );
      final InvoiceGroups g =
          groupInvoices(<InvoiceListItem>[inv], _today, _biz);
      expect(g.waitingForPayment.map((i) => i.id), contains('1'));
    });

    test('totalOwed uses only isOpen invoices', () {
      final List<InvoiceListItem> invoices = <InvoiceListItem>[
        _make(id: '1', status: InvoiceStatus.sent, total: 300), // isOpen
        _make(id: '2', status: InvoiceStatus.paid,
            total: 200, amountPaid: 200,
            paidAt: _today), // not open
        _make(id: '3', status: InvoiceStatus.draft, total: 100), // not isOpen
      ];
      final InvoiceGroups g = groupInvoices(invoices, _today, _biz);
      expect(g.totalOwed, 300);
    });

    test('totalOwed excludes invoices in a different currency', () {
      final List<InvoiceListItem> invoices = <InvoiceListItem>[
        _make(id: '1', status: InvoiceStatus.sent, total: 300, currency: 'EGP'),
        _make(id: '2', status: InvoiceStatus.sent, total: 100, currency: 'USD'),
      ];
      final InvoiceGroups g = groupInvoices(invoices, _today, 'EGP');
      expect(g.totalOwed, 300); // USD invoice excluded
    });

    test('totalLate counts only late invoices in business currency', () {
      final List<InvoiceListItem> invoices = <InvoiceListItem>[
        _make(id: '1', status: InvoiceStatus.sent, total: 400,
            dueAt: _today.subtract(const Duration(days: 2))),
        _make(id: '2', status: InvoiceStatus.sent, total: 200, currency: 'USD',
            dueAt: _today.subtract(const Duration(days: 2))),
      ];
      final InvoiceGroups g = groupInvoices(invoices, _today, 'EGP');
      expect(g.totalLate, 400);
    });

    test('needsAction: late first, then due soon, then drafts', () {
      final InvoiceListItem latestLate = _make(
        id: 'L1', status: InvoiceStatus.sent,
        dueAt: _today.subtract(const Duration(days: 1)),
      );
      final InvoiceListItem earliestLate = _make(
        id: 'L2', status: InvoiceStatus.sent,
        dueAt: _today.subtract(const Duration(days: 5)),
      );
      final InvoiceListItem dueSoon = _make(
        id: 'D1', status: InvoiceStatus.sent,
        dueAt: _today.add(const Duration(days: 3)),
      );
      final InvoiceListItem draft = _make(id: 'DR', status: InvoiceStatus.draft);

      final InvoiceGroups g = groupInvoices(
        <InvoiceListItem>[latestLate, earliestLate, dueSoon, draft],
        _today,
        _biz,
      );

      final List<String> ids = g.needsAction.map((i) => i.id).toList();
      // Late first, oldest first within late → L2 before L1
      expect(ids.indexOf('L2'), lessThan(ids.indexOf('L1')));
      // All late before dueSoon
      expect(ids.indexOf('L1'), lessThan(ids.indexOf('D1')));
      // dueSoon before draft
      expect(ids.indexOf('D1'), lessThan(ids.indexOf('DR')));
    });
  });
}
