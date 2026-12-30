import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/cart.dart' show changeFor;
import '../../domain/entities/pos_sale.dart';
import '../../domain/entities/sale_receipt.dart';
import '../cubit/pos_sale_state.dart';
import 'till_parts.dart';

/// One line of a printed receipt: a name, and what it costs.
typedef PaperRow = ({String label, String value, bool strong});

/// Paper is paper: black on white in both themes, as it will be printed.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper(
      {required this.shop,
      required this.meta,
      required this.items,
      required this.rows,
      required this.footer,
      super.key});
  final String shop;
  final List<String> meta;
  final List<PaperRow> items;
  final List<PaperRow> rows;
  final String footer;

  @override
  Widget build(BuildContext context) {
    final TextStyle ink = AppTextStyles.caption.copyWith(color: AppColors.lightTextPrimary);
    Widget line(PaperRow r) {
      final TextStyle style = r.strong ? AppTextStyles.bodyStrong.copyWith(color: AppColors.lightTextPrimary) : ink;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(child: Text(r.label, style: style)),
          const SizedBox(width: AppSpacing.md),
          Text(r.value, style: style),
        ]),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
          color: AppColors.lightSurface, borderRadius: BorderRadius.all(Radius.circular(AppRadius.card))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(shop, style: AppTextStyles.title.copyWith(color: AppColors.lightTextPrimary), textAlign: TextAlign.center),
        for (final String m in meta)
          if (m.isNotEmpty) Text(m, style: ink, textAlign: TextAlign.center),
        Divider(height: AppSpacing.xl, color: AppColors.lightBorder),
        ...items.map(line),
        Divider(height: AppSpacing.xl, color: AppColors.lightBorder),
        ...rows.map(line),
        const SizedBox(height: AppSpacing.md),
        Text(footer, style: ink, textAlign: TextAlign.center),
      ]),
    );
  }
}

/// The amount, the change to give, and the receipt to share or print.
class SaleDoneSheet extends StatelessWidget {
  const SaleDoneSheet({required this.done, required this.currency, required this.shopName, super.key});
  final PosSaleSuccess done;
  final String currency;
  final String shopName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String m(double v) => formatMoney(v, currencyCode: currency);
    final SaleReceipt? r = done.receipt;
    final PosExchange? swap = done.exchange;
    final double due = swap?.due ?? r?.total ?? done.params.due;
    final double? cash = done.params.cashReceived;
    final double? change = changeFor(due, cash);
    final bool later = done.params.payLater;
    return _Done(
      amount: m(due),
      note: later
          ? l.tillNotPaidYet
          : (r?.invoiceNumber == null ? l.tillStockUpdated : '${l.posInvoiceNumber} ${isolateText(r!.invoiceNumber!)}'),
      action: l.posNewSale,
      invoiceId: context.select((WorkspaceCubit c) => switch (c.state) {
                OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) => data.access.can('invoices'),
                _ => false,
              })
          ? r?.invoiceId
          : null,
      callout: (swap?.refund ?? 0) > 0
          ? (l.tillGiveBack, m(swap!.refund))
          : (change ?? 0) > 0
              ? (l.tillChangeToGive, m(change!))
              : null,
      paper: r == null
          ? null
          : ReceiptPaper(
              shop: _shop(context, r) ?? shopName,
              meta: <String>[
                <String?>[r.shopAddress, r.shopPhone]
                    .nonNulls
                    .where((String s) => s.isNotEmpty)
                    .map(isolateText)
                    .join(' · '),
                if ((r.taxNumber ?? '').isNotEmpty) l.tillTaxNumber(isolateText(r.taxNumber!)),
                '${l.posInvoiceNumber} ${isolateText(r.invoiceNumber ?? r.orderNumber ?? '')}',
                formatDateTime(r.issuedAt),
              ],
              items: <PaperRow>[
                for (final i in r.items)
                  (label: '${isolateText(i.name)} × ${formatNumber(i.quantity)}', value: m(i.total), strong: false),
              ],
              rows: <PaperRow>[
                if (r.vat > 0 || r.discount > 0) (label: l.posSubtotal, value: m(r.subtotal), strong: false),
                if (r.discount > 0) (label: l.posDiscount, value: '−${m(r.discount)}', strong: false),
                if (r.vat > 0)
                  (
                    label: r.vatMixed ? l.posVat : l.tillVatRate(formatNumber(r.vatRate)),
                    value: m(r.vat),
                    strong: false
                  ),
                (label: l.posTotal, value: m(r.total), strong: true),
                for (final p in r.payments)
                  (
                    label: swap != null && p.method == 'other'
                        ? l.tillExchangeCredit
                        : '${l.posPaid} · ${methodLabel(l, p.method)}',
                    value: m(p.amount),
                    strong: false
                  ),
                if (later) (label: l.tillNotPaidYet, value: '', strong: false),
                if (cash != null) (label: l.posCashReceived, value: m(cash), strong: false),
                if (change != null) (label: l.posChange, value: m(change), strong: false),
              ],
              footer: l.tillThanks,
            ),
    );
  }

  static String? _shop(BuildContext context, SaleReceipt r) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final String? name = ar && (r.shopNameAr ?? '').isNotEmpty ? r.shopNameAr : r.shopName;
    return (name ?? '').isEmpty ? null : name;
  }
}

/// The refund that was recorded.
class RefundDoneSheet extends StatelessWidget {
  const RefundDoneSheet({required this.result, required this.shopName, super.key});
  final PosReturn result;
  final String shopName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PosReturn r = result;
    String m(double v) => formatMoney(v, currencyCode: r.currency);
    return _Done(
      amount: m(r.refunded),
      note: l.tillBackOnShelf(isolateText(r.returnNumber)),
      action: l.done,
      callout: (l.tillGiveBack, methodLabel(l, r.refundMethod ?? 'cash')),
      paper: ReceiptPaper(
        shop: shopName,
        meta: <String>[
          '${l.posReturnTitle} ${isolateText(r.returnNumber)}',
          if (r.invoiceNumber != null) '${l.posInvoiceNumber} ${isolateText(r.invoiceNumber!)}',
          formatDateTime(r.createdAt),
          if ((r.reason ?? '').isNotEmpty) isolateText(r.reason!),
        ],
        items: <PaperRow>[
          for (final PosReturnItemLine i in r.items)
            (
              label: '${isolateText(i.description)} × ${formatNumber(i.quantity)}',
              value: m(i.lineTotal),
              strong: false
            ),
        ],
        rows: <PaperRow>[
          if (r.vatAmount > 0) (label: l.posSubtotal, value: m(r.subtotal), strong: false),
          if (r.vatAmount > 0) (label: l.posVat, value: m(r.vatAmount), strong: false),
          (label: l.tillReturnedTotal, value: m(r.total), strong: true),
        ],
        footer: l.tillKeepReceipt,
      ),
    );
  }
}

class _Done extends StatefulWidget {
  const _Done(
      {required this.amount,
      required this.note,
      required this.action,
      required this.callout,
      required this.paper,
      this.invoiceId});
  final String amount;
  final String note;
  final String action;

  /// What the cashier hands over now.
  final (String, String)? callout;
  final ReceiptPaper? paper;

  /// Set for people who may open invoices.
  final String? invoiceId;

  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> {
  final GlobalKey _paper = GlobalKey();

  /// The share sheet also offers Print on both systems.
  Future<void> _share() async {
    final String failed = AppLocalizations.of(context)!.tillShareFailed;
    try {
      final RenderRepaintBoundary box = _paper.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final Rect from = shareOrigin(context);
      final ui.Image image = await box.toImage(pixelRatio: 3);
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(ShareParams(
        files: <XFile>[XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png', name: 'receipt.png')],
        sharePositionOrigin: from,
      ));
    } catch (_) {
      if (mounted) AppSnackbar.error(context, failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      const Icon(Icons.check_circle_outline_rounded, size: 44, color: AppColors.positive),
      const SizedBox(height: AppSpacing.sm),
      Text(widget.amount, style: AppTextStyles.displayLarge, textAlign: TextAlign.center),
      Text(widget.note, style: AppTextStyles.caption.copyWith(color: softText(context)), textAlign: TextAlign.center),
      if (widget.callout case (final String label, final String value))
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: RqCard(child: AmountRow(label, value, strong: true, color: AppColors.warning)),
        ),
      if (widget.paper case final ReceiptPaper p) ...<Widget>[
        const SizedBox(height: AppSpacing.lg),
        RepaintBoundary(key: _paper, child: p),
      ],
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(label: widget.action, size: RqButtonSize.large, onPressed: () => Navigator.of(context).pop()),
      if (widget.paper != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(label: l.tillShareReceipt, icon: Icons.ios_share_rounded, onPressed: _share),
      ],
      if (widget.invoiceId case final String id)
        RqButton.ghost(
          label: l.tillOpenInvoice,
          icon: Icons.receipt_long_outlined,
          expand: true,
          onPressed: () {
            final GoRouter router = GoRouter.of(context);
            Navigator.of(context).pop();
            router.push('/invoice/$id');
          },
        ),
    ]);
  }
}
