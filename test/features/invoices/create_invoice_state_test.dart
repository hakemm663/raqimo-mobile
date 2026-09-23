import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_line_item.dart';
import 'package:raqimo/features/invoices/presentation/cubit/create_invoice_state.dart';

void main() {
  InvoiceLineItem item({required double price, required double qty}) =>
      InvoiceLineItem(description: 'x', unitPrice: price, quantity: qty);

  group('CreateInvoiceState totals', () {
    test('subtotal sums line totals', () {
      final CreateInvoiceState state = const CreateInvoiceState().copyWith(
        items: <InvoiceLineItem>[item(price: 100, qty: 2), item(price: 50, qty: 1)],
      );
      expect(state.subtotal, 250);
    });

    test('tax applies the default rate only when the tax line is on', () {
      final CreateInvoiceState on = const CreateInvoiceState().copyWith(
        items: <InvoiceLineItem>[item(price: 200, qty: 1)],
        applyVat: true,
      );
      expect(on.tax, closeTo(200 * defaultTaxRate, 1e-9));

      final CreateInvoiceState off = on.copyWith(applyVat: false);
      expect(off.tax, 0);
    });

    test('total = subtotal - discount + tax', () {
      final CreateInvoiceState state = const CreateInvoiceState().copyWith(
        items: <InvoiceLineItem>[item(price: 1000, qty: 1)],
        discount: 100,
        applyVat: true,
      );
      expect(state.total, closeTo(1000 - 100 + (1000 * defaultTaxRate), 1e-9));
    });

    test('canSubmit is false with no items', () {
      expect(const CreateInvoiceState().canSubmit, isFalse);
    });
  });
}
