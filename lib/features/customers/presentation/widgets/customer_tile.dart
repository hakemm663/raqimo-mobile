import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/customer.dart';

/// A customer in a list: who, how to reach them, and what they still owe.
class CustomerTile extends StatelessWidget {
  const CustomerTile({required this.customer, required this.currency, this.onTap, super.key});

  final Customer customer;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? contact = customer.phone ?? customer.email;
    return RqListRow(
      leading: RqAvatar(name: customer.nameFor(l.localeName)),
      title: isolateText(customer.nameFor(l.localeName)),
      subtitle: contact == null ? null : isolateText(contact),
      trailing: customer.outstanding <= 0
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(formatMoney(customer.outstanding, currencyCode: currency), style: AppTextStyles.bodyStrong),
                Text(
                  customer.overdueInvoices > 0 ? l.overdueCount(customer.overdueInvoices) : l.owesYou,
                  style: AppTextStyles.caption
                      .copyWith(color: customer.overdueInvoices > 0 ? AppColors.warning.ink(context) : null),
                ),
              ],
            ),
      onTap: onTap,
    );
  }
}
