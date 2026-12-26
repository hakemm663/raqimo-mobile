import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../domain/entities/invoice_event.dart';

// ─── Presentation model ───────────────────────────────────────────────────────

sealed class InvoiceDisplayEvent {
  const InvoiceDisplayEvent();
}

class InvoiceSingleEvent extends InvoiceDisplayEvent {
  const InvoiceSingleEvent(this.event);
  final InvoiceEvent event;
}

class InvoiceCollapsedViews extends InvoiceDisplayEvent {
  const InvoiceCollapsedViews({required this.count, required this.lastAt});
  final int count;
  final DateTime lastAt;
}

/// Merge consecutive `opened`/`viewed` events into a single collapsed row.
/// Other events pass through as-is. Order from the backend is preserved.
List<InvoiceDisplayEvent> collapseInvoiceEvents(List<InvoiceEvent> raw) {
  final List<InvoiceDisplayEvent> result = <InvoiceDisplayEvent>[];
  for (final InvoiceEvent e in raw) {
    final bool isView = e.type == 'opened' || e.type == 'viewed';
    if (isView && result.isNotEmpty && result.last is InvoiceCollapsedViews) {
      final InvoiceCollapsedViews prev = result.last as InvoiceCollapsedViews;
      result[result.length - 1] = InvoiceCollapsedViews(
        count: prev.count + 1,
        lastAt: e.createdAt.isAfter(prev.lastAt) ? e.createdAt : prev.lastAt,
      );
    } else if (isView) {
      result.add(InvoiceCollapsedViews(count: 1, lastAt: e.createdAt));
    } else {
      result.add(InvoiceSingleEvent(e));
    }
  }
  return result;
}

// ─── Widget ───────────────────────────────────────────────────────────────────

class InvoiceEventRow extends StatelessWidget {
  const InvoiceEventRow({required this.display, super.key});
  final InvoiceDisplayEvent display;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';

    return switch (display) {
      InvoiceCollapsedViews(:final int count, :final DateTime lastAt) =>
        _row(
          context: context,
          icon: Icons.visibility_outlined,
          color: Colors.teal,
          label: ar
              ? (count == 1 ? 'فتحها عميلك' : 'فتحها عميلك $count مرات، آخرها')
              : (count == 1 ? 'Opened by your customer' : 'Opened $count×, last'),
          when: formatDateTime(lastAt),
        ),
      InvoiceSingleEvent(:final InvoiceEvent event) => _row(
          context: context,
          icon: _icon(event.type),
          color: _color(event.type),
          label: ar
              ? _labelAr(event.type, event.channel)
              : _labelEn(event.type, event.channel),
          when: formatDateTime(event.createdAt),
        ),
    };
  }

  static Widget _row({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String label,
    required String when,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(label),
            const SizedBox(height: 2),
            Text(when, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ]),
    );
  }

  static IconData _icon(String type) => switch (type) {
        'created' => Icons.note_add_outlined,
        'sent' => Icons.send_outlined,
        'delivered' => Icons.mark_email_read_outlined,
        'downloaded' => Icons.download_outlined,
        'paid' => Icons.check_circle_outline,
        'partial_payment' || 'payment' => Icons.payments_outlined,
        'overdue' => Icons.warning_amber_outlined,
        'void' || 'voided' => Icons.block_outlined,
        'reminder_sent' => Icons.notifications_active_outlined,
        _ => Icons.circle_outlined,
      };

  static Color _color(String type) => switch (type) {
        'created' => Colors.grey,
        'sent' || 'delivered' || 'reminder_sent' => AppColors.brand,
        'downloaded' => Colors.teal,
        'paid' || 'partial_payment' || 'payment' => AppColors.positive,
        'overdue' || 'void' || 'voided' => AppColors.negative,
        _ => Colors.grey,
      };

  static String _labelEn(String type, String? channel) => switch (type) {
        'created' => 'Created',
        'sent' => 'Sent',
        'delivered' => 'Shared${_via(channel)}',
        'downloaded' => 'Downloaded by your customer',
        'paid' => 'Paid in full',
        'partial_payment' || 'payment' => 'Payment received',
        'overdue' => 'Became overdue',
        'void' || 'voided' => 'Voided',
        'reminder_sent' => 'Reminder sent',
        _ => type,
      };

  static String _labelAr(String type, String? channel) => switch (type) {
        'created' => 'تم الإنشاء',
        'sent' => 'تم الإصدار',
        'delivered' => 'تمت المشاركة${_viaAr(channel)}',
        'downloaded' => 'حمّلها عميلك',
        'paid' => 'سُددت بالكامل',
        'partial_payment' || 'payment' => 'تم استلام دفعة',
        'overdue' => 'أصبحت متأخرة',
        'void' || 'voided' => 'أُلغيت',
        'reminder_sent' => 'تم إرسال تذكير',
        _ => type,
      };

  static String _via(String? c) => switch (c) {
        'whatsapp' => ' on WhatsApp',
        'email' => ' by email',
        'sms' => ' by SMS',
        _ => '',
      };

  static String _viaAr(String? c) => switch (c) {
        'whatsapp' => ' عبر واتساب',
        'email' => ' بالبريد',
        'sms' => ' برسالة',
        _ => '',
      };
}
