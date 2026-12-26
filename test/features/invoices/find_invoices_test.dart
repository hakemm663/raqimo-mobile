import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/find_invoices.dart';

void main() {
  final DateTime today = DateTime(2026, 12, 26);
  InvoiceListItem inv(String n, InvoiceStatus s, {DateTime? due, double paid = 0, String? who}) => InvoiceListItem(
        id: n,
        invoiceNumber: n,
        customerName: who,
        total: 100,
        amountPaid: paid,
        currencyCode: 'EGP',
        status: s,
        issuedAt: today,
        dueAt: due,
      );
  final List<InvoiceListItem> all = <InvoiceListItem>[
    inv('INV-1', InvoiceStatus.sent, due: DateTime(2026, 12, 20), who: 'Nour'),
    inv('INV-2', InvoiceStatus.sent, due: DateTime(2027, 1, 20)),
    inv('INV-3', InvoiceStatus.paid, paid: 100),
    inv('INV-4', InvoiceStatus.draft),
  ];
  String ids(InvoiceFilter f, [String q = '']) =>
      findInvoices(all, today, filter: f, query: q).map((InvoiceListItem i) => i.id.substring(4)).join();

  test('late follows the due day, not the stored status', () => expect(ids(InvoiceFilter.late), '1'));
  test('open, paid and draft', () {
    expect(ids(InvoiceFilter.open), '12');
    expect(ids(InvoiceFilter.paid), '3');
    expect(ids(InvoiceFilter.draft), '4');
  });
  test('search looks at the number and the customer, inside the chosen view', () {
    expect(ids(InvoiceFilter.all, ' nour '), '1');
    expect(ids(InvoiceFilter.all, 'inv-3'), '3');
    expect(ids(InvoiceFilter.paid, 'nour'), '');
  });
}
