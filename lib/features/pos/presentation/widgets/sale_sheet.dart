import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../domain/entities/cart.dart';
import '../../domain/repositories/pos_repository.dart';
import '../cubit/cart_cubit.dart';
import 'till_parts.dart';

/// Opens the sale being rung up. Returns what to sell, or null when the
/// cashier goes back to the products or puts the sale aside.
Future<PosSaleParams?> showSaleSheet(BuildContext context, {required String currency, required double vat}) =>
    RqSheet.show<PosSaleParams>(
      context: context,
      title: AppLocalizations.of(context)!.tillCurrentSale,
      builder: (_) => _SaleSheet(cubit: context.read<CartCubit>(), currency: currency, vat: vat),
    );

class _SaleSheet extends StatefulWidget {
  const _SaleSheet({required this.cubit, required this.currency, required this.vat});
  final CartCubit cubit;
  final String currency;

  /// The business VAT %.
  final double vat;

  @override
  State<_SaleSheet> createState() => _SaleSheetState();
}

class _SaleSheetState extends State<_SaleSheet> {
  late final TextEditingController _discount = TextEditingController(
      text: widget.cubit.cart.discountValue > 0
          ? '${widget.cubit.cart.discountValue}'.replaceAll(RegExp(r'\.0$'), '')
          : '');
  final TextEditingController _cash = TextEditingController();
  late bool _showDiscount = widget.cubit.cart.discountValue > 0;
  String _method = 'cash';

  @override
  void dispose() {
    _discount.dispose();
    _cash.dispose();
    super.dispose();
  }

  String _m(double v) => formatMoney(v, currencyCode: widget.currency);

  void _applyDiscount({bool? percent}) =>
      widget.cubit.setDiscount(moneyOf(_discount) ?? 0, percent: percent ?? widget.cubit.cart.discountIsPercent);

  Future<void> _pickCustomer() => Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
        builder: (_) =>
            CustomersListPage(onSelect: (Customer c) => widget.cubit.setCustomer((id: c.id, name: c.displayName))),
      ));

  void _sell(Cart cart, {bool later = false}) {
    final Bill bill = cart.bill(widget.vat);
    final double due = cart.due(widget.vat);
    Navigator.of(context).pop(PosSaleParams(
      items: <({String description, int quantity, double unitPrice, String? productId})>[
        for (final CartLine l in cart.lines)
          (description: l.description, quantity: l.quantity, unitPrice: l.unitPrice, productId: l.productId),
      ],
      paymentMethod: _method,
      discount: bill.discount > 0 ? bill.discount : null,
      customerId: cart.customer?.id,
      payLater: later,
      exchange: cart.exchange,
      due: due,
      cashReceived: !later && _method == 'cash' && due > 0 ? moneyOf(_cash) : null,
    ));
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<CartCubit, CartState>(
        bloc: widget.cubit,
        listenWhen: (CartState a, CartState b) => !a.cart.isEmpty && b.cart.isEmpty,
        // The last line was removed, or the sale was put aside. After a sale this
        // sheet is already closing, and a pop would close the receipt instead.
        listener: (BuildContext c, _) {
          if (ModalRoute.of(c)?.isCurrent ?? false) Navigator.of(c).pop();
        },
        builder: (BuildContext context, CartState s) => _body(AppLocalizations.of(context)!, s.cart),
      );

  Widget _body(AppLocalizations l, Cart cart) {
    final Bill bill = cart.bill(widget.vat);
    final double due = cart.due(widget.vat);
    final double back = cart.giveBack(widget.vat);
    final double? cash = moneyOf(_cash);
    final bool takesCash = _method == 'cash' && due > 0;
    final bool short = takesCash && cash != null && cash < due;
    final bool needsRx = cart.rxNames.isNotEmpty && !cart.rxChecked;
    final bool ready = !cart.isEmpty && !short && !needsRx;
    final TextStyle soft = AppTextStyles.caption.copyWith(color: softText(context));
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (cart.exchange case final ExchangeDraft x)
        _ExchangeNote(x, credit: _m(x.credit), onCancel: () => widget.cubit.setExchange(null)),
      for (final (int i, CartLine line) in cart.lines.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(children: <Widget>[
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(isolateText(line.description),
                    style: AppTextStyles.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(
                    line.quantity == 1
                        ? _m(line.unitPrice)
                        : '${_m(line.unitPrice)} × ${formatNumber(line.quantity)} = ${_m(line.total)}',
                    style: soft),
              ]),
            ),
            RqStepper(
              value: line.quantity,
              max: line.stockMax,
              onChanged: (int q) => widget.cubit.setQuantity(i, q),
              decrementSemanticLabel: l.tillOneLess,
              incrementSemanticLabel: l.tillOneMore,
            ),
          ]),
        ),
      const Divider(height: AppSpacing.xl),
      if (bill.discount > 0 || bill.vat > 0) AmountRow(l.posSubtotal, _m(bill.subtotal)),
      if (bill.discount > 0) AmountRow(l.posDiscount, '−${_m(bill.discount)}', color: AppColors.warning),
      if (bill.vat > 0) AmountRow(bill.vatMixed ? l.posVat : l.tillVatRate(formatNumber(bill.vatRate)), _m(bill.vat)),
      AmountRow(l.posTotal, _m(bill.total), strong: true),
      if (cart.exchange case final ExchangeDraft x) ...<Widget>[
        AmountRow(l.tillExchangeCredit, '−${_m(x.credit > bill.total ? bill.total : x.credit)}'),
        back > 0
            ? AmountRow(l.tillGiveBack, _m(back), strong: true, color: AppColors.warning)
            : AmountRow(l.tillToPay, _m(due), strong: true),
      ],
      if (cart.exchange == null)
        if (_showDiscount)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: <Widget>[
              Expanded(
                child: RqField(
                  controller: _discount,
                  hint: l.posDiscount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: moneyInput,
                  onChanged: (_) => _applyDiscount(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 128,
                child: RqSegmented(
                  segments: <String>['%', widget.currency],
                  index: cart.discountIsPercent ? 0 : 1,
                  onChanged: (int i) => _applyDiscount(percent: i == 0),
                ),
              ),
            ]),
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RqButton.ghost(
                label: l.tillAddDiscount,
                icon: Icons.percent_rounded,
                expand: false,
                onPressed: () => setState(() => _showDiscount = true)),
          ),
      const SizedBox(height: AppSpacing.sm),
      RqListRow(
        leading: const RqIconTile(icon: Icons.person_outline_rounded, color: AppColors.brandTeal),
        title: cart.customer == null ? l.tillWalkIn : isolateText(cart.customer!.name),
        subtitle: cart.customer == null ? l.tillWalkInHint : null,
        onTap: _pickCustomer,
        showChevron: cart.customer == null,
        trailing: cart.customer == null
            ? null
            : RqIconChip(
                tooltip: l.tillNoCustomer,
                onTap: () => widget.cubit.setCustomer(null),
                child: const Icon(Icons.close_rounded)),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(back > 0 ? l.tillRefundBy : l.ordersHowPaid, style: AppTextStyles.bodyStrong),
      const SizedBox(height: AppSpacing.sm),
      MethodChips(value: _method, onChanged: (String m) => setState(() => _method = m)),
      if (takesCash) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqField(
          controller: _cash,
          label: l.posCashReceived,
          hint: formatNumber(due),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: moneyInput,
          onChanged: (_) => setState(() {}),
        ),
        if (short)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(l.tillNotEnough, style: AppTextStyles.bodyStrong.copyWith(color: AppColors.negative)),
          )
        else if (changeFor(due, cash) case final double change)
          AmountRow(l.posChange, _m(change), strong: true, color: AppColors.positive),
      ],
      if (cart.rxNames.isNotEmpty) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        CheckboxListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: cart.rxChecked,
          onChanged: (bool? v) => widget.cubit.setRxChecked(v ?? false),
          title: Text(l.tillRxChecked, style: AppTextStyles.bodyStrong),
          subtitle: Text(cart.rxNames.map(isolateText).join('، '), style: soft),
        ),
      ],
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
        label: back > 0 ? l.tillExchangeBack(_m(back)) : l.tillCharge(_m(due)),
        size: RqButtonSize.large,
        onPressed: ready ? () => _sell(cart) : null,
      ),
      if (cart.exchange == null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Row(children: <Widget>[
          Expanded(
              child: RqButton.secondary(label: l.tillHold, icon: Icons.pause_rounded, onPressed: widget.cubit.hold)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: RqButton.secondary(
                  label: l.tillPayLater, onPressed: needsRx ? null : () => _sell(cart, later: true))),
        ]),
      ],
    ]);
  }
}

class _ExchangeNote extends StatelessWidget {
  const _ExchangeNote(this.draft, {required this.credit, required this.onCancel});
  final ExchangeDraft draft;
  final String credit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(children: <Widget>[
        const RqIconTile(icon: Icons.swap_horiz_rounded, color: AppColors.brandTeal),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(l.tillExchangeFor(isolateText(draft.invoiceNumber)), style: AppTextStyles.bodyStrong),
            Text('${draft.items.map(isolateText).join('، ')} · $credit',
                style: AppTextStyles.caption.copyWith(color: softText(context))),
          ]),
        ),
        RqIconChip(tooltip: l.tillCancelExchange, onTap: onCancel, child: const Icon(Icons.close_rounded)),
      ]),
    );
  }
}

/// Sales put aside. Tapping one brings it back.
Future<void> showHeldSales(BuildContext context, {required String currency, required double vat}) => RqSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context)!.tillHeldTitle,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext sheet) {
        final CartCubit cubit = context.read<CartCubit>();
        return BlocBuilder<CartCubit, CartState>(
          bloc: cubit,
          builder: (BuildContext c, CartState s) {
            final AppLocalizations l = AppLocalizations.of(c)!;
            if (s.held.isEmpty) return RqEmptyState(title: l.tillHeldEmpty, icon: Icons.pause_circle_outline_rounded);
            return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              for (final HeldSale h in s.held)
                RqListRow(
                  title: h.cart.customer == null
                      ? h.cart.lines.map((CartLine x) => isolateText(x.description)).join('، ')
                      : isolateText(h.cart.customer!.name),
                  subtitle: '${formatTime(h.at)} · ${formatMoney(h.cart.bill(vat).total, currencyCode: currency)}',
                  onTap: () {
                    cubit.resume(h);
                    Navigator.of(sheet).pop();
                  },
                  trailing: RqIconChip(
                      tooltip: l.tillDiscard, onTap: () => cubit.discard(h), child: const Icon(Icons.close_rounded)),
                ),
            ]);
          },
        );
      },
    );
