import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/ui/rq_icon_tile.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../../domain/entities/invoice_status.dart';
import '../pages/invoice_detail_page.dart';

/// Shared invoice row used by both InvoicesListPage and the Sales tab.
///
/// Shows a tinted icon tile, customer + number, status label,
/// total amount, and a due/late hint. Large text safe (amounts drop
/// below the name instead of truncating).
///
/// Supply [onTap] to override navigation (the Sales tab injects its own
/// cubit refresh); omit it to let the tile navigate to InvoiceDetailPage.
class InvoiceTile extends StatelessWidget {
  const InvoiceTile({
    required this.invoice,
    this.onTap,
    this.onReturn,
    super.key,
  });

  final InvoiceListItem invoice;

  /// Override the tap target. When null the tile opens InvoiceDetailPage.
  final VoidCallback? onTap;

  /// Called after returning from InvoiceDetailPage (only used when [onTap]
  /// is null so the tile navigates itself).
  final VoidCallback? onReturn;

  // ── helpers ───────────────────────────────────────────────────────────────

  String? _initials() {
    final List<String> words =
        (invoice.customerName ?? '').trim().split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();
    if (words.isEmpty) return null;
    return (words.length > 1
            ? '${words[0].characters.first}${words[1].characters.first}'
            : words[0].characters.take(2).toString())
        .toUpperCase();
  }

  /// What the customer did last. The rest (made, sent, paid) is
  /// in the status already.
  String? _news(AppLocalizations l) {
    if (invoice.lastEvent case (:final String type, :final DateTime at) when invoice.isOpen) {
      final String when = formatDayMonth(at);
      return switch (type) {
        'viewed' || 'link_opened' => l.invoiceLastOpened(when),
        'pdf_downloaded' => l.invoiceLastDownloaded(when),
        _ => null,
      };
    }
    return null;
  }

  Color _tint(bool isLate) => isLate
      ? AppColors.warning
      : invoice.status == InvoiceStatus.paid
          ? AppColors.positive
          : invoice.isOpen
              ? AppColors.info
              : AppColors.brandBlue;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime today = DateTime.now();
    final bool isLate = invoice.isLateOn(today);
    final String? initials = _initials();

    final DateTime todayDay = DateTime(today.year, today.month, today.day);

    final int? daysLate = isLate && invoice.dueAt != null
        ? todayDay.difference(DateTime(invoice.dueAt!.year, invoice.dueAt!.month, invoice.dueAt!.day)).inDays
        : null;

    final int? daysUntilDue = !isLate && invoice.isOpen && invoice.dueAt != null
        ? DateTime(invoice.dueAt!.year, invoice.dueAt!.month, invoice.dueAt!.day).difference(todayDay).inDays
        : null;

    final String statusLabel = switch (invoice.status) {
      InvoiceStatus.sent => l.statusSent,
      InvoiceStatus.partial => l.statusPartlyPaid,
      InvoiceStatus.draft => l.statusDraft,
      InvoiceStatus.paid => l.statusPaid,
      InvoiceStatus.overdue => l.statusOverdue,
      InvoiceStatus.cancelled => l.statusCancelled,
      InvoiceStatus.voided => l.statusVoided,
    };

    Widget? rightSecondary;
    if (invoice.status == InvoiceStatus.paid && invoice.paidAt != null) {
      rightSecondary = Text(
        '${l.salesPaidOn} ${formatDate(invoice.paidAt!)}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.positive.ink(context)),
        textAlign: TextAlign.end,
      );
    } else if (daysLate != null) {
      rightSecondary = Text(
        localDigits(l.daysLate(daysLate)),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.warning.ink(context),
              fontWeight: FontWeight.w600,
            ),
        textAlign: TextAlign.end,
      );
    } else if (daysUntilDue != null) {
      rightSecondary = Text(
        localDigits(l.salesDueInDays(daysUntilDue)),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.info.ink(context)),
        textAlign: TextAlign.end,
      );
    }

    final bool largeText = MediaQuery.textScalerOf(context).scale(10) > 13;

    final Widget amounts = Column(
      crossAxisAlignment: largeText ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          formatMoney(invoice.total, currencyCode: invoice.currencyCode),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (invoice.status == InvoiceStatus.partial) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            l.invoiceAmountLeft(formatMoney(invoice.outstanding, currencyCode: invoice.currencyCode)),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.warning.ink(context), fontSize: 11),
          ),
        ] else if (rightSecondary != null) ...<Widget>[
          const SizedBox(height: 2),
          rightSecondary,
        ],
      ],
    );

    return InkWell(
      onTap: onTap ??
          () async {
            await Navigator.of(context, rootNavigator: true).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => InvoiceDetailPage(invoiceId: invoice.id),
              ),
            );
            onReturn?.call();
          },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            RqIconTile(
              color: _tint(isLate),
              icon: initials == null ? Icons.receipt_long_outlined : null,
              initials: initials,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    isolateText(invoice.customerName?.isNotEmpty == true ? invoice.customerName! : l.noCustomer),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${isolateText(invoice.invoiceNumber)} · $statusLabel',
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  if (_news(l) case final String news)
                    Text(
                      news,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  if (largeText) amounts,
                ],
              ),
            ),
            if (!largeText) ...<Widget>[const SizedBox(width: 12), amounts],
          ],
        ),
      ),
    );
  }
}
