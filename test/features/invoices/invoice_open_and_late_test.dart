import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';

// ── InvoiceListItem helpers ───────────────────────────────────────────────────

InvoiceListItem _item(InvoiceStatus status,
        {double paid = 0, DateTime? due}) =>
    InvoiceListItem(
        id: '1',
        invoiceNumber: 'INV-2026-0001',
        customerName: 'Demo',
        total: 100,
        amountPaid: paid,
        currencyCode: 'EGP',
        status: status,
        issuedAt: DateTime(2026, 12),
        dueAt: due);

// ── Invoice helpers ───────────────────────────────────────────────────────────

Invoice _inv(InvoiceStatus status, {double paid = 0, DateTime? due}) => Invoice(
      id: '1',
      invoiceNumber: 'INV-2026-0001',
      status: status,
      currency: 'EGP',
      issueDate: DateTime(2026, 12, 1),
      dueDate: due,
      subtotal: 100,
      discountAmount: 0,
      vatRate: 0,
      vatAmount: 0,
      total: 100,
      amountPaid: paid,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
      items: const <InvoiceItem>[],
    );

void main() {
  // ── InvoiceListItem ──────────────────────────────────────────────────────
  test('open means sent, partly paid or overdue, never paid, draft or void', () {
    expect(<InvoiceStatus>[
      for (final InvoiceStatus s in InvoiceStatus.values)
        if (_item(s, paid: s == InvoiceStatus.paid ? 100 : 40).isOpen) s,
    ], <InvoiceStatus>[
      InvoiceStatus.sent,
      InvoiceStatus.partial,
      InvoiceStatus.overdue,
    ]);
  });

  test('InvoiceListItem: sent + past due = late', () {
    final InvoiceListItem i =
        _item(InvoiceStatus.sent, due: DateTime(2026, 12, 16));
    expect(i.isLateOn(DateTime(2026, 12, 16, 23)), isFalse);
    expect(i.isLateOn(DateTime(2026, 12, 17)), isTrue);
  });

  // ── Invoice.isLateOn ─────────────────────────────────────────────────────
  group('Invoice.isLateOn', () {
    final DateTime due = DateTime(2026, 12, 15);
    final DateTime dayAfter = DateTime(2026, 12, 16);
    final DateTime dueDay = DateTime(2026, 12, 15, 10); // same calendar day

    test('sent + past due date = late', () {
      expect(_inv(InvoiceStatus.sent, due: due).isLateOn(dayAfter), isTrue);
    });

    test('partly paid (partial) + past due date = late', () {
      expect(
          _inv(InvoiceStatus.partial, paid: 40, due: due).isLateOn(dayAfter),
          isTrue);
    });

    test('due today (same calendar day) = not late', () {
      expect(_inv(InvoiceStatus.sent, due: due).isLateOn(dueDay), isFalse);
    });

    test('paid = not late even if past due date', () {
      expect(
          _inv(InvoiceStatus.paid, paid: 100, due: due).isLateOn(dayAfter),
          isFalse);
    });

    test('overdue status + past due date = late', () {
      expect(_inv(InvoiceStatus.overdue, due: due).isLateOn(dayAfter), isTrue);
    });
  });

  // ── Outstanding total must exclude drafts ─────────────────────────────────
  // The InvoicesListPage banner shows outstanding = open.fold(i.outstanding).
  // A draft invoice must NOT inflate this total.
  group('Outstanding total excludes drafts', () {
    final List<InvoiceListItem> mixed = <InvoiceListItem>[
      _item(InvoiceStatus.sent),   // outstanding = 100, isOpen = true
      _item(InvoiceStatus.draft),  // outstanding = 100, isOpen = false → exclude
      _item(InvoiceStatus.partial, paid: 40), // outstanding = 60, isOpen = true
      _item(InvoiceStatus.paid, paid: 100),   // outstanding = 0, isOpen = false
      _item(InvoiceStatus.voided), // outstanding = 100, isOpen = false → exclude
    ];

    final List<InvoiceListItem> open =
        mixed.where((InvoiceListItem i) => i.isOpen).toList();

    test('open list has only sent and partial', () {
      expect(open.length, 2);
      expect(open.map((InvoiceListItem i) => i.status),
          containsAll(<InvoiceStatus>[InvoiceStatus.sent, InvoiceStatus.partial]));
    });

    test('outstanding sum equals open invoices only, not drafts', () {
      // The fix: outstanding = open.fold(...) not all-active.fold(...)
      final double outstandingFromOpen =
          open.fold<double>(0, (double s, InvoiceListItem i) => s + i.outstanding);
      // sent=100 + partial=60 = 160 (draft's 100 must NOT be included)
      expect(outstandingFromOpen, 160.0,
          reason: 'draft invoice must not inflate the outstanding total');

      // Demonstrate what the OLD (broken) code produced:
      final List<InvoiceListItem> active =
          mixed.where((InvoiceListItem i) => i.status != InvoiceStatus.voided).toList();
      final double wrongTotal =
          active.fold<double>(0, (double s, InvoiceListItem i) => s + i.outstanding);
      // sent=100 + draft=100 + partial=60 + paid=0 = 260 — wrong!
      expect(wrongTotal, 260.0, reason: 'old broken total included drafts');
      expect(outstandingFromOpen, isNot(wrongTotal),
          reason: 'the fix must differ from the broken value');
    });
  });
}
