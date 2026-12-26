import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_line_item.dart';
import 'package:raqimo/features/invoices/presentation/cubit/create_invoice_state.dart';

void main() {
  InvoiceLineItem item({required double price, required double qty}) =>
      InvoiceLineItem(description: 'x', unitPrice: price, quantity: qty);

  group('CreateInvoiceState totals (same formula as the database)', () {
    test('subtotal sums line totals', () {
      final CreateInvoiceState state = const CreateInvoiceState().copyWith(
        items: <InvoiceLineItem>[item(price: 100, qty: 2), item(price: 50, qty: 1)],
      );
      expect(state.subtotal, 250);
    });

    test('VAT uses the business rate and only when switched on', () {
      final CreateInvoiceState on = const CreateInvoiceState(vatRate: 14, applyVat: true).copyWith(
        items: <InvoiceLineItem>[item(price: 200, qty: 1)],
      );
      expect(on.tax, 28);
      expect(on.copyWith(applyVat: false).tax, 0);
    });

    test('VAT is charged on the discounted amount (regression: was on the subtotal)', () {
      final CreateInvoiceState state = const CreateInvoiceState(vatRate: 14, applyVat: true).copyWith(
        items: <InvoiceLineItem>[item(price: 1000, qty: 1)],
        discount: 100,
      );
      // DB: vat = round((1000 - 100) * 14 / 100, 2) = 126; total = 900 + 126
      expect(state.tax, 126);
      expect(state.total, 1026);
    });

    test('amounts round to 2 decimals like the database', () {
      final CreateInvoiceState state = const CreateInvoiceState(vatRate: 14, applyVat: true).copyWith(
        items: <InvoiceLineItem>[item(price: 33.33, qty: 3)],
      );
      expect(state.subtotal, 99.99);
      expect(state.tax, 14); // 13.9986 → 14.00
      expect(state.total, 113.99);
    });

    test('a discount larger than the subtotal never makes the total negative', () {
      final CreateInvoiceState state = const CreateInvoiceState().copyWith(
        items: <InvoiceLineItem>[item(price: 50, qty: 1)],
        discount: 80,
      );
      expect(state.total, 0);
    });

    test('canSubmit is false with no items', () {
      expect(const CreateInvoiceState().canSubmit, isFalse);
    });
  });
}
