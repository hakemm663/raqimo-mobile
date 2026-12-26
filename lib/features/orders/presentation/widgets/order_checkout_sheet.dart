import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/order.dart';

/// What was chosen; a null method means the customer pays later.
typedef CheckoutChoice = ({String? method});

Future<CheckoutChoice?> showOrderCheckout(BuildContext context, CommerceOrder order) => RqSheet.show<CheckoutChoice>(
      context: context,
      title: AppLocalizations.of(context)!.ordersInvoice,
      builder: (_) => _Checkout(order: order),
    );

class _Checkout extends StatefulWidget {
  const _Checkout({required this.order});
  final CommerceOrder order;

  @override
  State<_Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<_Checkout> {
  static const List<PaymentMethod> _methods = <PaymentMethod>[
    PaymentMethod.cash,
    PaymentMethod.card,
    PaymentMethod.instapay,
    PaymentMethod.wallet,
    PaymentMethod.bankTransfer,
  ];
  PaymentMethod _method = PaymentMethod.cash;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(formatMoney(widget.order.total, currencyCode: widget.order.currency), style: AppTextStyles.headline),
        const SizedBox(height: AppSpacing.lg),
        Text(l.ordersHowPaid, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.sm),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
          for (final PaymentMethod m in _methods)
            RqChip(
              label: isAr ? m.labelAr : m.label,
              selected: m == _method,
              onTap: () => setState(() => _method = m),
            ),
        ]),
        const SizedBox(height: AppSpacing.lg),
        RqButton.primary(
          label: l.ordersPaidNow,
          icon: Icons.payments_outlined,
          onPressed: () => Navigator.of(context).pop<CheckoutChoice>((method: _method.wire)),
        ),
        const SizedBox(height: AppSpacing.sm),
        RqButton.secondary(
          label: l.ordersPayLater,
          onPressed: () => Navigator.of(context).pop<CheckoutChoice>((method: null)),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l.ordersInvoiceHint, style: AppTextStyles.caption),
      ],
    );
  }
}
