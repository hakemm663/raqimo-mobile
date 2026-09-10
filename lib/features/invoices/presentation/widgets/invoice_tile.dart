import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/entities/invoice_status.dart';
import '../pages/invoice_detail_page.dart';
import 'invoice_status_chip.dart';

/// Premium invoice row: a tappable card with a status-tinted leading rail,
/// customer + number + due date, the total, a status chip, and an
/// outstanding hint when the invoice is partially paid.
class InvoiceTile extends StatelessWidget {
  const InvoiceTile({required this.invoice, this.onReturn, super.key});

  final InvoiceListItem invoice;

  /// Called after returning from the detail page (e.g. to refresh the list).
  final VoidCallback? onReturn;

  Color _statusColor() => switch (invoice.status) {
        InvoiceStatus.paid => AppColors.positive,
        InvoiceStatus.overdue => AppColors.negative,
        InvoiceStatus.partial => AppColors.warning,
        InvoiceStatus.sent => AppColors.info,
        _ => AppColors.darkTextSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color statusColor = _statusColor();
    final bool overdue = invoice.dueAt != null &&
        invoice.dueAt!.isBefore(DateTime.now()) &&
        invoice.status != InvoiceStatus.paid &&
        invoice.status != InvoiceStatus.voided;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => InvoiceDetailPage(invoiceId: invoice.id),
              ),
            );
            onReturn?.call();
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 4,
                  height: 42,
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        invoice.customerName ?? 'No customer',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          Text(invoice.invoiceNumber,
                              style: Theme.of(context).textTheme.bodySmall),
                          if (invoice.dueAt != null) ...<Widget>[
                            Text('  ·  ',
                                style: Theme.of(context).textTheme.bodySmall),
                            Text(
                              'Due ${DateFormat('MMM d').format(invoice.dueAt!)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: overdue ? AppColors.negative : null,
                                    fontWeight:
                                        overdue ? FontWeight.w600 : null,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      formatMoney(invoice.total,
                          currencyCode: invoice.currencyCode),
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    InvoiceStatusChip(status: invoice.status),
                    if (invoice.status == InvoiceStatus.partial) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        '${formatMoney(invoice.outstanding, currencyCode: invoice.currencyCode)} left',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.warning, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
