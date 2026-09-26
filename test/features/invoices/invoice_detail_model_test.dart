import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/invoices/data/models/invoice_detail_model.dart';

void main() {
  group('InvoiceDetailModel.fromJson null tolerance', () {
    test('does not throw and defaults when item numbers/strings are null', () {
      final InvoiceDetailModel model = InvoiceDetailModel.fromJson(
        <String, dynamic>{
          'id': 'inv-1',
          // 'invoice_number' intentionally missing
          'status': 'draft',
          'customer': <String, dynamic>{
            // id / name intentionally null
            'phone': '0100',
          },
          'items': <dynamic>[
            <String, dynamic>{
              'id': 'item-1',
              'description': null,
              'quantity': null,
              'unit_price': null,
              'line_total': null,
            },
          ],
        },
      );

      expect(model.invoiceNumber, '');
      expect(model.customer?.name, '');
      expect(model.customer?.id, '');
      final item = model.items.single;
      expect(item.description, '');
      expect(item.quantity, 0);
      expect(item.unitPrice, 0);
      expect(item.lineTotal, 0);
    });
  });
}
