import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../../domain/entities/invoice_status.dart';
import '../cubit/invoice_detail_cubit.dart';
import '../cubit/invoice_detail_state.dart';
import 'invoice_detail_actions.dart';
import 'invoice_info_widgets.dart';
import 'invoice_journey_tracker.dart';
import 'invoice_timeline.dart';
import 'repeat_invoice_sheet.dart';

/// The main body for a loaded invoice. Extracted to keep the page file thin.
class InvoiceDetailBody extends StatelessWidget {
  const InvoiceDetailBody({required this.state, super.key});
  final InvoiceDetailLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Invoice invoice = state.invoice;
    final bool repeats = canRepeat(invoice) &&
        switch (context.watch<WorkspaceCubit?>()?.state) {
          OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) => data.access.canWrite('invoices'),
          _ => false,
        };

    return Scaffold(
      appBar: RqAppBar(
        title: invoice.invoiceNumber,
        actions: <Widget>[
          if (invoice.isShareable)
            state.shareLoading
                ? const InvoiceLoadingChip()
                : RqIconChip(
                    tooltip: l.tooltipShare,
                    onTap: () => invoiceShare(context, state),
                    child: const Icon(Icons.share_outlined),
                  ),
          if (invoice.status != InvoiceStatus.voided)
            state.pdfLoading
                ? const InvoiceLoadingChip()
                : RqIconChip(
                    tooltip: 'PDF',
                    onTap: () => invoicePdf(context, state),
                    child: const Icon(Icons.picture_as_pdf_outlined),
                  ),
          if (invoice.canVoid || repeats)
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              tooltip: MaterialLocalizations.of(context).showMenuTooltip,
              onSelected: (String v) {
                if (v == 'void') invoiceVoid(context);
                if (v == 'repeat') repeatInvoice(context, invoice);
              },
              itemBuilder: (_) => <PopupMenuEntry<String>>[
                if (repeats) PopupMenuItem<String>(value: 'repeat', child: Text(l.schedRepeat)),
                if (invoice.canVoid)
                  PopupMenuItem<String>(
                    value: 'void',
                    child: Text(l.voidInvoice, style: TextStyle(color: AppColors.negative.ink(context))),
                  ),
              ],
              child: const RqIconChipFace(child: Icon(Icons.more_vert_rounded)),
            ),
        ],
      ),
      body: RqRefresh(
        onRefresh: () => context.read<InvoiceDetailCubit>().load(invoice.id, quiet: true),
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, pageBottomPadding(context)),
          children: <Widget>[
            // ── Customer + amount due ────────────────────────────────────────
            _CustomerAmountHeader(invoice: invoice),
            const SizedBox(height: 20),

            // ── 3-step journey (not shown for draft) ────────────────────────
            if (!invoice.isDraft && invoice.status != InvoiceStatus.voided) ...<Widget>[
              InvoiceJourneyTracker(invoice: invoice, events: state.events),
              const SizedBox(height: 20),
            ],

            // ── Primary action ───────────────────────────────────────────────
            if (invoice.isDraft) ...<Widget>[
              RqButton.primary(
                label: l.sendInvoice,
                icon: Icons.send_outlined,
                onPressed: () => invoiceSend(context),
              ),
              const SizedBox(height: 8),
            ],
            if (invoice.canRecordPayment && invoice.outstanding > 0) ...<Widget>[
              RqButton.primary(
                label: '${l.recordPayment} · ${formatMoney(invoice.outstanding, currencyCode: invoice.currency)}',
                icon: Icons.check_circle_outline,
                onPressed: () => invoiceRecordPayment(context, state),
              ),
              const SizedBox(height: 8),
            ],
            if (invoice.isShareable && invoice.status != InvoiceStatus.paid) ...<Widget>[
              RqButton.secondary(
                icon: Icons.notifications_active_outlined,
                label: l.remindCustomer,
                onPressed: () => invoiceRemind(context, state),
              ),
              const SizedBox(height: 8),
            ],

            // ── Items ────────────────────────────────────────────────────────
            const SizedBox(height: 8),
            InvoiceItemsContent(items: invoice.items, currency: invoice.currency),

            // ── Totals ───────────────────────────────────────────────────────
            const SizedBox(height: 16),
            InvoiceTotalsCard(invoice: invoice),

            // ── Payments ─────────────────────────────────────────────────────
            if (state.payments.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              InvoicePaymentsContent(
                payments: state.payments,
                onDelete: (Payment p) => invoiceDeletePayment(context, p),
              ),
            ],

            // ── Notes ────────────────────────────────────────────────────────
            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              _SectionLabel(l.notes),
              const SizedBox(height: 8),
              Text(invoice.notes!, style: Theme.of(context).textTheme.bodyMedium),
            ],

            // ── Share link (shown after user shares) ────────────────────────
            if (state.shareUrl != null) ...<Widget>[
              const SizedBox(height: 20),
              InvoiceShareLinkCard(url: state.shareUrl!),
            ],

            // ── History ──────────────────────────────────────────────────────
            if (state.events.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              _SectionLabel(l.activity),
              const SizedBox(height: 8),
              for (final InvoiceDisplayEvent e in collapseInvoiceEvents(state.events)) InvoiceEventRow(display: e),
            ],
          ],
        ),
      ),
    );
  }
}

/// Customer name + dates on the left; outstanding/total on the right.
class _CustomerAmountHeader extends StatelessWidget {
  const _CustomerAmountHeader({required this.invoice});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool hasOutstanding = invoice.outstanding > 0 && invoice.status != InvoiceStatus.voided;
    final DateTime today = DateTime.now();
    final bool isLate = invoice.isLateOn(today);
    final String locale = Localizations.localeOf(context).languageCode;
    final String displayName = locale == 'ar' && (invoice.customer?.nameAr?.isNotEmpty ?? false)
        ? invoice.customer!.nameAr!
        : (invoice.customer?.name ?? l.noCustomer);

    // "X days late" — calendar-day difference, same rule as the list view
    int? daysLate;
    if (isLate && invoice.dueDate != null) {
      final DateTime due = invoice.dueDate!;
      final int d =
          DateTime(today.year, today.month, today.day).difference(DateTime(due.year, due.month, due.day)).inDays;
      if (d > 0) daysLate = d;
    }

    final TextStyle? secondary = Theme.of(context).textTheme.bodySmall;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(displayName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              // Issue date
              Text(formatDate(invoice.issueDate), style: secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
              // Due date — own line in secondary grey
              if (invoice.dueDate != null) ...<Widget>[
                const SizedBox(height: 1),
                Text(
                  '${l.dueDate}: ${formatDate(invoice.dueDate!)}',
                  style: secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              // "X days late" — own line in amber, only when overdue
              if (daysLate != null) ...<Widget>[
                const SizedBox(height: 1),
                Text(l.daysLate(daysLate),
                    style: secondary?.copyWith(color: AppColors.warning.ink(context)), maxLines: 1),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              hasOutstanding
                  ? formatMoney(invoice.outstanding, currencyCode: invoice.currency)
                  : formatMoney(invoice.total, currencyCode: invoice.currency),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isLate ? AppColors.warning.ink(context) : null,
                  ),
            ),
            Text(
              hasOutstanding ? l.stillOwed : l.total,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ],
    );
  }
}

/// A section heading in sentence case — matches section title style.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}
