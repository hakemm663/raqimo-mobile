import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';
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
      create: (_) =>
          getIt<InvoiceDetailCubit>()..load(invoiceId),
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
        InvoiceDetailLoading() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        InvoiceDetailError(:final message) => Scaffold(
            appBar: const RaqimoAppBar(title: 'Invoice'),
            body: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(message),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context
                      .read<InvoiceDetailCubit>()
                      .load(''),
                  child: const Text('Retry'),
                ),
              ]),
            ),
          ),
        InvoiceDetailLoaded(:final invoice, :final shareUrl, :final shareLoading) =>
          _LoadedView(
              invoice: invoice,
              shareUrl: shareUrl,
              shareLoading: shareLoading),
      },
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({
    required this.invoice,
    this.shareUrl,
    required this.shareLoading,
  });
  final Invoice invoice;
  final String? shareUrl;
  final bool shareLoading;

  Future<void> _share(BuildContext context) async {
    final url = await context.read<InvoiceDetailCubit>().share(invoice.id);
    if (!context.mounted) return;
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not create a share link. Please try again.'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => _ShareSheet(url: url),
    );
  }

  Future<void> _void(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: const Text('Void invoice?'),
        content: const Text(
            'This will mark the invoice as void. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: const Text('Void'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final String? error =
          await context.read<InvoiceDetailCubit>().voidInvoice(invoice.id);
      if (!context.mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: AppColors.negative),
        );
        return;
      }
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _setStatus(BuildContext context, String status) async {
    final String? error =
        await context.read<InvoiceDetailCubit>().updateStatus(invoice.id, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Status updated'),
        backgroundColor: error == null ? AppColors.positive : AppColors.negative,
      ),
    );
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
      invoiceId: invoice.id,
      amount: result.amount,
      currency: invoice.currency,
      method: result.method.wire,
      reference: result.reference,
      paidAt: result.paidAt,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Payment recorded'),
        backgroundColor: error == null ? AppColors.positive : AppColors.negative,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canShare = invoice.isShareable;
    final canVoid = invoice.status != InvoiceStatus.voided;

    return Scaffold(
      appBar: RaqimoAppBar(
        title: invoice.invoiceNumber,
        actions: [
          if (canShare)
            shareLoading
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.share_outlined),
                    tooltip: 'Share',
                    onPressed: () => _share(context),
                  ),
          if (canVoid)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'void') {
                  _void(context);
                } else {
                  _setStatus(context, v);
                }
              },
              itemBuilder: (_) => <PopupMenuEntry<String>>[
                if (invoice.status != InvoiceStatus.draft)
                  const PopupMenuItem<String>(
                      value: 'draft', child: Text('Mark as Draft')),
                if (invoice.status != InvoiceStatus.sent)
                  const PopupMenuItem<String>(
                      value: 'sent', child: Text('Mark as Sent')),
                if (invoice.status != InvoiceStatus.overdue)
                  const PopupMenuItem<String>(
                      value: 'overdue', child: Text('Mark as Overdue')),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'void',
                  child: Text('Void invoice',
                      style: TextStyle(color: AppColors.negative)),
                ),
              ],
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              _StatusRow(invoice: invoice),
              const SizedBox(height: 16),
              if (invoice.customer != null) ...[
                _InfoCard(
                  title: 'Customer',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(invoice.customer!.name,
                          style: Theme.of(context).textTheme.titleMedium),
                      if (invoice.customer!.company != null) ...[
                        const SizedBox(height: 2),
                        Text(invoice.customer!.company!,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      if (invoice.customer!.phone != null) ...[
                        const SizedBox(height: 2),
                        Text(invoice.customer!.phone!,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _InfoCard(
                title: 'Dates',
                child: Row(children: [
                  Expanded(
                    child: _LabelValue(
                      label: 'Issue date',
                      value: DateFormat('MMM d, y').format(invoice.issueDate),
                    ),
                  ),
                  if (invoice.dueDate != null)
                    Expanded(
                      child: _LabelValue(
                        label: 'Due date',
                        value:
                            DateFormat('MMM d, y').format(invoice.dueDate!),
                        valueColor: invoice.dueDate!.isBefore(DateTime.now()) &&
                                invoice.status != InvoiceStatus.paid
                            ? AppColors.negative
                            : null,
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Line items',
                child: Column(
                  children: [
                    for (final item in invoice.items) ...[
                      Row(children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.description),
                              Text(
                                '${_qty(item.quantity)} × ${formatMoney(item.unitPrice, currencyCode: invoice.currency)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(formatMoney(item.lineTotal,
                            currencyCode: invoice.currency)),
                      ]),
                      if (item != invoice.items.last)
                        const Divider(height: 16),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _TotalsCard(invoice: invoice, isDark: isDark),
              if (invoice.outstanding > 0 &&
                  invoice.status != InvoiceStatus.voided) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(
                      'Record payment · ${formatMoney(invoice.outstanding, currencyCode: invoice.currency)}',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.positive,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _recordPayment(context),
                  ),
                ),
              ],
              if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'Notes',
                  child: Text(invoice.notes!,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
              ],
              if (shareUrl != null) ...[
                const SizedBox(height: 12),
                _ShareLinkCard(url: shareUrl!),
              ],
              const SizedBox(height: 32),
            ]),
          ),
        ],
      ),
    );
  }

  String _qty(double q) =>
      q == q.truncateToDouble() ? q.toInt().toString() : q.toStringAsFixed(2);
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.invoice});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      InvoiceStatusChip(status: invoice.status),
      const Spacer(),
      Text(
        formatMoney(invoice.total, currencyCode: invoice.currency),
        style: Theme.of(context)
            .textTheme
            .headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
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
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(children: [
        _Row('Subtotal', invoice.subtotal, invoice.currency),
        if (invoice.discountAmount > 0)
          _Row('Discount', -invoice.discountAmount, invoice.currency,
              color: AppColors.positive),
        if (invoice.vatRate > 0)
          _Row('Tax (${invoice.vatRate.toStringAsFixed(0)}%)',
              invoice.vatAmount, invoice.currency),
        const Divider(height: 20),
        _Row('Total', invoice.total, invoice.currency, bold: true),
        if (invoice.amountPaid > 0) ...[
          _Row('Paid', invoice.amountPaid, invoice.currency,
              color: AppColors.positive),
          _Row('Outstanding', invoice.outstanding, invoice.currency,
              color: invoice.outstanding > 0 ? AppColors.negative : null,
              bold: true),
        ],
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.amount, this.currency,
      {this.color, this.bold = false});
  final String label;
  final double amount;
  final String currency;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: bold ? FontWeight.w600 : null,
          color: color,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Text(label, style: style),
        const Spacer(),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Theme.of(context).colorScheme.primary)),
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
      Text(value,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: valueColor)),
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
              style: const TextStyle(color: AppColors.brand, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
        IconButton(
          icon: const Icon(Icons.copy_outlined, size: 18),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: url));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Link copied to clipboard')),
            );
          },
        ),
      ]),
    );
  }
}

/// Value returned by [_RecordPaymentSheet] when the owner confirms.
class _PaymentResult {
  const _PaymentResult({
    required this.amount,
    required this.method,
    required this.paidAt,
    this.reference,
  });
  final double amount;
  final PaymentMethod method;
  final DateTime paidAt;
  final String? reference;
}

/// Bottom sheet to record a manual payment against an invoice. Amount is
/// prefilled to the outstanding balance; the owner picks how they were paid.
class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({required this.invoice});
  final Invoice invoice;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  late final TextEditingController _amountController = TextEditingController(
    text: widget.invoice.outstanding.toStringAsFixed(2),
  );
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
    final double? amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Enter a valid amount');
      return;
    }
    if (amount > widget.invoice.outstanding + 0.01) {
      setState(() => _amountError =
          'Cannot exceed outstanding ${formatMoney(widget.invoice.outstanding, currencyCode: widget.invoice.currency)}');
      return;
    }
    Navigator.of(context).pop(_PaymentResult(
      amount: amount,
      method: _method,
      paidAt: _paidAt,
      reference: _referenceController.text.trim().isEmpty
          ? null
          : _referenceController.text.trim(),
    ));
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
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Record payment',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Invoice ${widget.invoice.invoiceNumber}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _amountController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${widget.invoice.currency} ',
              errorText: _amountError,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_amountError != null) setState(() => _amountError = null);
            },
          ),
          const SizedBox(height: 16),
          Text('Method', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final PaymentMethod m in PaymentMethod.values)
                ChoiceChip(
                  label: Text(m.label),
                  selected: _method == m,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(
                    '${_paidAt.year}-${_paidAt.month.toString().padLeft(2, '0')}-${_paidAt.day.toString().padLeft(2, '0')}',
                  ),
                  onPressed: _pickDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _referenceController,
            decoration: const InputDecoration(
              labelText: 'Reference (optional)',
              hintText: 'Transaction ID, note…',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.positive,
                foregroundColor: Colors.white,
              ),
              onPressed: _submit,
              child: const Text('Confirm payment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Icon(Icons.share_outlined, size: 40, color: AppColors.brand),
          const SizedBox(height: 12),
          Text('Invoice share link',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(url,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF25D366), // WhatsApp green
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Send via WhatsApp'),
              onPressed: () async {
                final Uri wa = Uri.parse(
                    'https://wa.me/?text=${Uri.encodeComponent('Here is your invoice: $url')}');
                await launchUrl(wa, mode: LaunchMode.externalApplication);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.ios_share),
              label: const Text('Share…'),
              onPressed: () {
                Navigator.of(context).pop();
                Share.share('Here is your invoice: $url');
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              icon: const Icon(Icons.copy_outlined),
              label: const Text('Copy link'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Link copied to clipboard')),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
