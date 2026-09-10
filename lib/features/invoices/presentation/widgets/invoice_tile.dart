import 'package:flutter/material.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../pages/invoice_detail_page.dart';
import 'invoice_status_chip.dart';

class InvoiceTile extends StatelessWidget {
  const InvoiceTile({required this.invoice, super.key});

  final InvoiceListItem invoice;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(invoice.customerName ?? 'No customer'),
      subtitle: Text(invoice.invoiceNumber),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            formatMoney(invoice.total, currencyCode: invoice.currencyCode),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 4),
          InvoiceStatusChip(status: invoice.status),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceDetailPage(invoiceId: invoice.id),
        ),
      ),
    );
  }
}
