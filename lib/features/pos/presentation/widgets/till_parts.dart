import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';

/// The ways a counter takes money, in the server's words.
const List<(String, IconData)> tillMethods = <(String, IconData)>[
  ('cash', Icons.payments_outlined),
  ('card', Icons.credit_card_rounded),
  ('instapay', Icons.send_to_mobile_rounded),
  ('mobile_wallet', Icons.account_balance_wallet_outlined),
];

String methodLabel(AppLocalizations l, String method) => switch (method) {
      'cash' => l.posMethodCash,
      'card' => l.posMethodCard,
      'instapay' => l.posMethodInstapay,
      'mobile_wallet' => l.posMethodMobileWallet,
      'bank_transfer' => l.posMethodBankTransfer,
      _ => l.posMethodOther,
    };

Color softText(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

final List<TextInputFormatter> moneyInput = numberInput();

double? moneyOf(TextEditingController c) => numberOf(c);

class MethodChips extends StatelessWidget {
  const MethodChips({required this.value, required this.onChanged, super.key});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
      for (final (String m, IconData icon) in tillMethods)
        RqChip(label: methodLabel(l, m), icon: icon, selected: m == value, onTap: () => onChanged(m)),
    ]);
  }
}

/// A label and its amount on one line.
class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.value, {this.strong = false, this.color, super.key});
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: SizedBox(
          width: double.infinity,
          // The value goes under its label when the text is large.
          child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpacing.sm, children: <Widget>[
            Text(label,
                style: strong ? AppTextStyles.bodyStrong : AppTextStyles.body.copyWith(color: softText(context))),
            Text(value,
                style: (strong ? AppTextStyles.title : AppTextStyles.bodyStrong).copyWith(color: color?.ink(context))),
          ]),
        ),
      );
}
