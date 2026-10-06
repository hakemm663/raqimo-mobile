import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// NOTE for lead: add `path_provider: ^2.1.x` to pubspec.yaml for a robust
// Android Downloads path. The current implementation uses a known stable path
// (/storage/emulated/0/Download) which works on most Android 10+ devices
// without WRITE_EXTERNAL_STORAGE permission. For a production-grade
// solution that covers older devices and OEM variants, path_provider +
// getExternalStorageDirectory() is recommended.

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/brand_bar_actions.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_event.dart';
import '../../domain/entities/invoice_status.dart';
import '../cubit/invoice_detail_cubit.dart';
import '../cubit/invoice_detail_state.dart';
import '../widgets/invoice_status_chip.dart';

class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InvoiceDetailCubit>()..load(invoiceId),
      child: const _InvoiceDetailView(),
    );
  }
}

class _InvoiceDetailView extends StatelessWidget {
  const _InvoiceDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceDetailCubit, InvoiceDetailState>(
      builder: (context, state) => switch (state) {
        InvoiceDetailLoading() => const Scaffold(body: Center(child: CircularProgressIndicator())),
        InvoiceDetailError(:final message) => Scaffold(
            appBar: RaqimoAppBar(title: AppLocalizations.of(context)!.invoiceTitle),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<InvoiceDetailCubit>().retry(),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ]),
              ),
            ),
          ),
        InvoiceDetailLoaded() => _LoadedView(state: state),
      },
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({required this.state});
  final InvoiceDetailLoaded state;

  Invoice get invoice => state.invoice;

  String _message(BuildContext context, String url) {
    final String amount = formatMoney(invoice.outstanding > 0 ? invoice.outstanding : invoice.total,
        currencyCode: invoice.currency);
    final String name = invoice.customer?.name ?? '';
    return AppLocalizations.of(context)!.whatsAppInvoiceMessage(name, invoice.invoiceNumber, amount, url);
  }

  Future<void> _share(BuildContext context) async {
    final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
    final (String? url, String? error) = await cubit.share();
    if (!context.mounted) return;
    if (url == null) {
      AppSnackbar.error(context, error ?? AppLocalizations.of(context)!.couldNotCreateShareLink);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ShareSheet(
        url: url,
        message: _message(context, url),
        phone: invoice.customer?.phone,
        onShared: cubit.markShared,
      ),
    );
  }

  Future<void> _send(BuildContext context) async {
    final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
    final String? error = await cubit.send();
    if (!context.mounted) return;
    if (error != null) {
      AppSnackbar.error(context, error);
      return;
    }
    AppSnackbar.success(context, AppLocalizations.of(context)!.invoiceSentShareLink);
  }

  Future<void> _pdf(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final (List<int>? bytes, String? error) = await context.read<InvoiceDetailCubit>().pdf();
    if (!context.mounted) return;
    if (bytes == null) {
      AppSnackbar.error(context, error ?? l.pdfCouldNotBeCreated);
      return;
    }

    // Write bytes to a named temp file so the share sheet can display a proper
    // PDF preview (XFile.fromData is less reliable on iOS for document sharing).
    final String name = '${invoice.invoiceNumber}.pdf';
    File? tmpFile;
    try {
      tmpFile = File('${Directory.systemTemp.path}/$name');
      await tmpFile.writeAsBytes(bytes, flush: true);
    } catch (_) {
      tmpFile = null;
    }

    // Show bottom sheet with Share + Save to device options.
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => _PdfActionsSheet(
        name: name,
        bytes: bytes,
        tmpFile: tmpFile,
        invoiceNumber: invoice.invoiceNumber,
      ),
    );
  }


  Future<void> _void(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(AppLocalizations.of(context)!.voidInvoiceTitle),
        content: Text(AppLocalizations.of(context)!.voidInvoiceBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(AppLocalizations.of(context)!.keep)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: Text(AppLocalizations.of(context)!.voidAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final String? error = await context.read<InvoiceDetailCubit>().voidInvoice();
    if (!context.mounted) return;
    if (error != null) {
      AppSnackbar.error(context, error);
    } else {
      AppSnackbar.success(context, AppLocalizations.of(context)!.invoiceVoided);
    }
  }

  Future<void> _recordPayment(BuildContext context) async {
    final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
    final _PaymentResult? result = await showModalBottomSheet<_PaymentResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RecordPaymentSheet(invoice: invoice),
    );
    if (result == null || !context.mounted) return;
    final String? error = await cubit.recordPayment(
      amount: result.amount,
      currency: invoice.currency,
      method: result.method.wire,
      reference: result.reference,
      paidAt: result.paidAt,
    );
    if (!context.mounted) return;
    if (error == null) {
      AppSnackbar.success(context, AppLocalizations.of(context)!.paymentRecorded);
    } else {
      AppSnackbar.error(context, error);
    }
  }

  Future<void> _deletePayment(BuildContext context, Payment p) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(AppLocalizations.of(context)!.removePaymentTitle),
        content: Text(AppLocalizations.of(context)!.removePaymentBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(AppLocalizations.of(context)!.cancel)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: Text(AppLocalizations.of(context)!.remove),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final String? error = await context.read<InvoiceDetailCubit>().deletePayment(p.id);
    if (!context.mounted) return;
    if (error != null) AppSnackbar.error(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String locale = Localizations.localeOf(context).languageCode;
    final DateFormat dateFmt = DateFormat.yMMMd(locale);

    return Scaffold(
      appBar: RaqimoAppBar(
        title: invoice.invoiceNumber,
        actions: <Widget>[
          if (invoice.isShareable) ...<Widget>[
            state.shareLoading
                ? const SizedBox(
                    width: 42,
                    height: 42,
                    child: Center(
                      child: SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  )
                : AppBarActionChip(
                    tooltip: l.tooltipShare,
                    onTap: () => _share(context),
                    child: const Icon(Icons.share_outlined, size: 20),
                  ),
            const SizedBox(width: 8),
          ],
          if (invoice.status != InvoiceStatus.voided) ...<Widget>[
            state.pdfLoading
                ? const SizedBox(
                    width: 42,
                    height: 42,
                    child: Center(
                      child: SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  )
                : AppBarActionChip(
                    tooltip: 'PDF',
                    onTap: () => _pdf(context),
                    child: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                  ),
            const SizedBox(width: 8),
          ],
          if (invoice.canVoid)
            PopupMenuButton<String>(
              onSelected: (String v) {
                if (v == 'void') _void(context);
              },
              itemBuilder: (_) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'void',
                  child: Text(l.voidInvoice,
                      style: const TextStyle(color: AppColors.negative)),
                ),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<InvoiceDetailCubit>().load(invoice.id, quiet: true),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, RaqimoBottomNavBar.listClearance(context)),
          children: [
            _StatusRow(invoice: invoice),
            if (invoice.isDraft) ...[
              const SizedBox(height: 12),
              _Banner(
                icon: Icons.edit_note,
                text: l.invoiceDraftBannerText,
              ),
              const SizedBox(height: 10),
              RaqimoButton.filled(
                icon: const Icon(Icons.send_outlined, color: Colors.white, size: 18),
                label: l.sendInvoice,
                onPressed: () => _send(context),
              ),
            ],
            const SizedBox(height: 16),
            if (invoice.customer != null) ...[
              _InfoCard(
                title: l.customer,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    locale == 'ar' && (invoice.customer!.nameAr?.isNotEmpty ?? false)
                        ? invoice.customer!.nameAr!
                        : invoice.customer!.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  if (invoice.customer!.company != null) ...[
                    const SizedBox(height: 2),
                    Text(invoice.customer!.company!,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis),
                  ],
                  if (invoice.customer!.phone != null) ...[
                    const SizedBox(height: 2),
                    Text(invoice.customer!.phone!,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
            ],
            _InfoCard(
              title: l.dates,
              child: Row(children: [
                Expanded(child: _LabelValue(label: l.issued, value: dateFmt.format(invoice.issueDate))),
                if (invoice.dueDate != null)
                  Expanded(
                    child: _LabelValue(
                      label: l.dueDate,
                      value: dateFmt.format(invoice.dueDate!),
                      valueColor: invoice.status == InvoiceStatus.overdue ? AppColors.negative : null,
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            _InfoCard(
              title: l.items,
              child: Column(children: [
                for (final item in invoice.items) ...[
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.description, overflow: TextOverflow.ellipsis, maxLines: 3),
                        Text(
                          '${_qty(item.quantity)} × ${formatMoney(item.unitPrice, currencyCode: invoice.currency)}',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: Text(
                        formatMoney(item.lineTotal, currencyCode: invoice.currency),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ]),
                  if (item != invoice.items.last) const Divider(height: 16),
                ],
              ]),
            ),
            const SizedBox(height: 12),
            _TotalsCard(invoice: invoice, isDark: isDark),
            if (invoice.canRecordPayment && invoice.outstanding > 0) ...[
              const SizedBox(height: 16),
              RaqimoButton.filled(
                icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                label: '${l.recordPayment} · ${formatMoney(invoice.outstanding, currencyCode: invoice.currency)}',
                onPressed: () => _recordPayment(context),
              ),
            ],
            if (state.payments.isNotEmpty) ...[
              const SizedBox(height: 12),
              _InfoCard(
                title: l.payments,
                child: Column(children: [
                  for (final Payment p in state.payments)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.payments_outlined, color: AppColors.positive),
                      title: Text(formatMoney(p.amount, currencyCode: p.currency)),
                      subtitle: Text([
                        dateFmt.format(p.paidAt),
                        if (PaymentMethod.fromWire(p.method) case final PaymentMethod m)
                          locale == 'ar' ? m.labelAr : m.label,
                        if (p.reference != null && p.reference!.isNotEmpty) p.reference!,
                      ].join(' · ')),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        tooltip: l.tooltipRemovePayment,
                        onPressed: () => _deletePayment(context, p),
                      ),
                    ),
                ]),
              ),
            ],
            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _InfoCard(
                title: l.notes,
                child: Text(invoice.notes!, style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
            if (state.shareUrl != null) ...[
              const SizedBox(height: 12),
              _ShareLinkCard(url: state.shareUrl!),
            ],
            if (state.events.isNotEmpty) ...[
              const SizedBox(height: 12),
              _InfoCard(
                title: l.activity,
                child: Column(children: [
                  for (final _DisplayEvent e in _collapseEvents(state.events))
                    _EventRow(display: e),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _qty(double q) => q == q.truncateToDouble() ? q.toInt().toString() : q.toStringAsFixed(2);
}

// ─── Activity feed helpers ────────────────────────────────────────────────────

/// Presentation-layer wrapper: either one event or N consecutive view events
/// collapsed into a single "Opened 5×, last …" row.
sealed class _DisplayEvent {
  const _DisplayEvent();
}

class _SingleEvent extends _DisplayEvent {
  const _SingleEvent(this.event);
  final InvoiceEvent event;
}

class _CollapsedViews extends _DisplayEvent {
  const _CollapsedViews({required this.count, required this.lastAt});
  final int count;
  final DateTime lastAt;
}

/// Merge consecutive `opened`/`viewed` events into a single [_CollapsedViews].
/// Other events pass through as [_SingleEvent].
List<_DisplayEvent> _collapseEvents(List<InvoiceEvent> raw) {
  final List<_DisplayEvent> result = <_DisplayEvent>[];
  for (final InvoiceEvent e in raw) {
    final bool isView = e.type == 'opened' || e.type == 'viewed';
    if (isView && result.isNotEmpty && result.last is _CollapsedViews) {
      final _CollapsedViews prev = result.last as _CollapsedViews;
      result[result.length - 1] = _CollapsedViews(
        count: prev.count + 1,
        lastAt: e.createdAt.isAfter(prev.lastAt) ? e.createdAt : prev.lastAt,
      );
    } else if (isView) {
      result.add(_CollapsedViews(count: 1, lastAt: e.createdAt));
    } else {
      result.add(_SingleEvent(e));
    }
  }
  return result;
}

// ─── Activity row widget ──────────────────────────────────────────────────────

class _EventRow extends StatelessWidget {
  const _EventRow({required this.display});

  final _DisplayEvent display;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final DateFormat fmt = DateFormat.yMMMd(ar ? 'ar' : 'en').add_jm();

    return switch (display) {
      _CollapsedViews(:final int count, :final DateTime lastAt) => _row(
          context: context,
          icon: Icons.visibility_outlined,
          color: Colors.teal,
          label: ar
              ? (count == 1
                  ? 'فتحها عميلك'
                  : 'فتحها عميلك $count مرات، آخرها')
              : (count == 1 ? 'Opened by your customer' : 'Opened $count×, last'),
          when: fmt.format(lastAt),
        ),
      _SingleEvent(:final InvoiceEvent event) => _row(
          context: context,
          icon: _icon(event.type),
          color: _color(event.type),
          label: ar
              ? _labelAr(event.type, event.channel)
              : _labelEn(event.type, event.channel),
          when: fmt.format(event.createdAt),
        ),
    };
  }

  /// Icon + label on first line; timestamp indented on second line so they
  /// never collide even at large text scales.
  static Widget _row({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String label,
    required String when,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label),
                const SizedBox(height: 2),
                Text(when, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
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

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Row(children: [
        Icon(icon, color: Colors.amber.shade700, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ]),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.invoice});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      InvoiceStatusChip(status: invoice.status),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          formatMoney(invoice.total, currencyCode: invoice.currency),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.invoice, required this.isDark});
  final Invoice invoice;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Builder(builder: (BuildContext context) {
        final AppLocalizations l = AppLocalizations.of(context)!;
        return Column(children: [
          _Row(l.subtotal, invoice.subtotal, invoice.currency),
          if (invoice.discountAmount > 0)
            _Row(l.discount, -invoice.discountAmount, invoice.currency, color: AppColors.positive),
          if (invoice.vatRate > 0)
            _Row(l.vatWithRate(invoice.vatRate.toStringAsFixed(0)),
                invoice.vatAmount, invoice.currency),
          const Divider(height: 20),
          _Row(l.total, invoice.total, invoice.currency, bold: true),
          if (invoice.amountPaid > 0) ...[
            _Row(l.paid, invoice.amountPaid, invoice.currency, color: AppColors.positive),
            _Row(l.stillOwed, invoice.outstanding, invoice.currency,
                color: invoice.outstanding > 0 ? AppColors.negative : null, bold: true),
          ],
        ]);
      }),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.amount, this.currency, {this.color, this.bold = false});
  final String label;
  final double amount;
  final String currency;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: bold ? FontWeight.w600 : null,
          color: color,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Flexible(
          child: Text(label, style: style, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 8),
        Text(formatMoney(amount, currencyCode: currency), style: style),
      ]),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 2),
      Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: valueColor)),
    ]);
  }
}

class _ShareLinkCard extends StatelessWidget {
  const _ShareLinkCard({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.link_outlined, color: AppColors.brand, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(url,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: AppColors.brand, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
        IconButton(
          icon: const Icon(Icons.copy_outlined, size: 18),
          tooltip: AppLocalizations.of(context)!.tooltipCopyLink,
          onPressed: () {
            Clipboard.setData(ClipboardData(text: url));
            AppSnackbar.success(context, AppLocalizations.of(context)!.linkCopied);
          },
        ),
      ]),
    );
  }
}

/// Value returned by [_RecordPaymentSheet] when the owner confirms.
class _PaymentResult {
  const _PaymentResult({required this.amount, required this.method, required this.paidAt, this.reference});
  final double amount;
  final PaymentMethod method;
  final DateTime paidAt;
  final String? reference;
}

/// Records money the owner received outside Raqimo (InstaPay, cash, …).
/// Amount defaults to the balance; the backend rejects overpayment too.
class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({required this.invoice});
  final Invoice invoice;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  late final TextEditingController _amountController =
      TextEditingController(text: widget.invoice.outstanding.toStringAsFixed(2));
  final TextEditingController _referenceController = TextEditingController();
  PaymentMethod _method = PaymentMethod.instapay;
  DateTime _paidAt = DateTime.now();
  String? _amountError;

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _submit() {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double? amount = double.tryParse(_amountController.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _amountError = l.enterValidAmount);
      return;
    }
    if (amount > widget.invoice.outstanding + 0.005) {
      final String max = formatMoney(widget.invoice.outstanding, currencyCode: widget.invoice.currency);
      setState(() => _amountError = l.moreThanOwed(max));
      return;
    }
    final String ref = _referenceController.text.trim();
    Navigator.of(context).pop(_PaymentResult(amount: amount, method: _method, paidAt: _paidAt, reference: ref.isEmpty ? null : ref));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _paidAt = picked);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.only(left: 20, right: 20, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            Builder(builder: (BuildContext ctx) {
              final AppLocalizations l = AppLocalizations.of(ctx)!;
              final String locale = Localizations.localeOf(ctx).languageCode;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l.recordPayment, style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(l.recordPaymentSubtitle(widget.invoice.invoiceNumber),
                      style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l.amountReceived,
                      prefixText: '${widget.invoice.currency} ',
                      errorText: _amountError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) {
                      if (_amountError != null) setState(() => _amountError = null);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(l.howPaid, style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final PaymentMethod m in PaymentMethod.values)
                        ChoiceChip(
                          label: Text(locale == 'ar' ? m.labelAr : m.label),
                          selected: _method == m,
                          onSelected: (_) => setState(() => _method = m),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(DateFormat.yMMMd(locale).format(_paidAt)),
                    onPressed: _pickDate,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _referenceController,
                    maxLength: 120,
                    decoration: InputDecoration(
                      labelText: l.reference,
                      hintText: l.referenceHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  RaqimoButton.filled(
                    onPressed: _submit,
                    label: l.savePayment,
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.url, required this.message, required this.onShared, this.phone});
  final String url;
  final String message;
  final String? phone;
  final Future<void> Function(String channel) onShared;

  @override
  Widget build(BuildContext context) {
    // Ensure all buttons clear the floating nav pill. listClearance accounts
    // for the pill height (70 px) + the raw device safe-area inset + a gap,
    // which is correct whether the sheet is shown from inside or above the
    // shell (extra whitespace at the bottom is better than hidden buttons).
    final double bottomClearance = RaqimoBottomNavBar.listClearance(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, bottomClearance),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Icon(Icons.share_outlined, size: 40, color: AppColors.brand),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context)!.invoiceLinkForCustomer, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context)!.invoiceLinkNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(url, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: _GradientWhatsAppButton(
              label: AppLocalizations.of(context)!.sendOnWhatsApp,
              onPressed: () async {
                final bool opened = await launchUrl(whatsAppUri(message, phone: phone), mode: LaunchMode.externalApplication);
                if (opened) await onShared('whatsapp');
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.ios_share),
              label: Text(AppLocalizations.of(context)!.shareEllipsis),
              onPressed: () async {
                Navigator.of(context).pop();
                final ShareResult r = await Share.share(message);
                if (r.status == ShareResultStatus.success) await onShared('manual');
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              icon: const Icon(Icons.copy_outlined),
              label: Text(AppLocalizations.of(context)!.tooltipCopyLink),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                Navigator.of(context).pop();
                AppSnackbar.success(context, AppLocalizations.of(context)!.linkCopied);
              },
            ),
          ),
        ]),
    );
  }
}

/// Full-width brand-gradient button with a WhatsApp chat icon.
///
/// Uses the same hero gradient as [RaqimoButton.filled] so the CTA palette
/// is consistent across the app; the icon keeps WhatsApp recognisable.
class _GradientWhatsAppButton extends StatelessWidget {
  const _GradientWhatsAppButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return RaqimoButton.filled(
      onPressed: onPressed,
      label: label,
      icon: const Icon(Icons.chat_outlined, color: Colors.white),
    );
  }
}

/// Bottom sheet offering Share + Save-to-device for a generated PDF.
class _PdfActionsSheet extends StatefulWidget {
  const _PdfActionsSheet({
    required this.name,
    required this.bytes,
    required this.invoiceNumber,
    this.tmpFile,
  });

  final String name;
  final List<int> bytes;
  final String invoiceNumber;
  final File? tmpFile;

  @override
  State<_PdfActionsSheet> createState() => _PdfActionsSheetState();
}

class _PdfActionsSheetState extends State<_PdfActionsSheet> {
  bool _saving = false;

  Future<void> _share() async {
    Navigator.of(context).pop();
    final XFile xf = widget.tmpFile != null
        ? XFile(widget.tmpFile!.path)
        : XFile.fromData(
            Uint8List.fromList(widget.bytes),
            mimeType: 'application/pdf',
            name: widget.name,
          );
    await Share.shareXFiles(<XFile>[xf], subject: widget.invoiceNumber);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final String? error = await _savePdfToDevice(
      bytes: widget.bytes,
      name: widget.name,
      tmpFile: widget.tmpFile,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (error == null) {
      AppSnackbar.success(
        context,
        Platform.isAndroid
            ? (isAr ? 'تم الحفظ في مجلد التنزيلات' : 'Saved to Downloads')
            : (isAr ? 'اختر «حفظ في الملفات» لحفظه على الجهاز' : 'Choose "Save to Files" to save it to your device'),
      );
      if (Platform.isIOS) Navigator.of(context).pop();
    } else {
      AppSnackbar.error(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final double bottomClearance = RaqimoBottomNavBar.listClearance(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, bottomClearance),
      child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Container(
          width: 40, height: 4,
          decoration: BoxDecoration(
              color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 20),
        const Icon(Icons.picture_as_pdf_outlined, size: 40, color: AppColors.brand),
        const SizedBox(height: 12),
        Text(
          widget.invoiceNumber,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: RaqimoButton.filled(
            loading: _saving,
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.download_outlined, color: Colors.white, size: 18),
            label: Platform.isAndroid
                ? (isAr ? 'حفظ في التنزيلات' : 'Save to Downloads')
                : (isAr ? 'حفظ في الملفات' : 'Save to Files'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.ios_share),
            label: Text(isAr ? 'مشاركة…' : 'Share…'),
            onPressed: _saving ? null : _share,
          ),
        ),
        const SizedBox(height: 4),
      ]),
    );
  }
}

/// Save PDF bytes to the device.
///
/// Android: writes to /storage/emulated/0/Download (scoped storage — no
/// WRITE_EXTERNAL_STORAGE needed on Android 10+).
/// iOS: triggers the share sheet where the user picks "Save to Files".
///
/// NOTE for lead: add `path_provider: ^2.1.x` to pubspec.yaml for a robust
/// cross-device Android path. See also `open_file: ^3.x` for auto-opening
/// the saved file. Current implementation covers Android 10+ devices.
Future<String?> _savePdfToDevice({
  required List<int> bytes,
  required String name,
  required File? tmpFile,
}) async {
  try {
    if (Platform.isAndroid) {
      final Directory dir = Directory('/storage/emulated/0/Download');
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final File dest = File('${dir.path}/$name');
      await dest.writeAsBytes(bytes, flush: true);
      return null;
    } else {
      // iOS — trigger system share sheet; user taps "Save to Files".
      final XFile xf = tmpFile != null
          ? XFile(tmpFile.path)
          : XFile.fromData(
              Uint8List.fromList(bytes),
              mimeType: 'application/pdf',
              name: name,
            );
      await Share.shareXFiles(<XFile>[xf]);
      return null;
    }
  } catch (e) {
    return e.toString();
  }
}
