import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/pressable_card.dart';
import '../../domain/entities/customer.dart';

/// Premium customer row: gradient avatar chip, name, and contact line, in a
/// tappable card matching the invoice/expense list treatment.
class CustomerTile extends StatelessWidget {
  const CustomerTile({required this.customer, this.onTap, this.currency = 'EGP', super.key});

  final Customer customer;
  final VoidCallback? onTap;

  /// The business currency the balance is reported in.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final String initial =
        customer.name.isEmpty ? '?' : customer.name[0].toUpperCase();
    final String? contact = <String>[
      if (customer.phone != null) customer.phone!,
      if (customer.email != null) customer.email!,
    ].join(' · ').trim().isEmpty
        ? null
        : <String>[
            if (customer.phone != null) customer.phone!,
            if (customer.email != null) customer.email!,
          ].join(' · ');

    return PressableCard(
      onTap: onTap,
      child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient:
                        const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[Color(0xFF2680EB), Color(0xFF1FA6C9), Color(0xFF10B981)],
                        ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(initial,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(ar && (customer.nameAr?.isNotEmpty ?? false) ? customer.nameAr! : customer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      if (contact != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(contact,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                if (customer.outstanding > 0)
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
                    Text(formatMoney(customer.outstanding, currencyCode: currency),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700, color: AppColors.negative)),
                    Text(
                      customer.overdueInvoices > 0
                          ? l.overdueCount(customer.overdueInvoices)
                          : l.owesYou,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: customer.overdueInvoices > 0 ? Colors.orange : null),
                    ),
                  ])
                else if (onTap != null)
                  const Icon(Icons.chevron_right, size: 20),
              ],
            ),
    );
  }
}
