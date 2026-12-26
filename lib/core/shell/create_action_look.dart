import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'app_tabs.dart';

/// The same picture, colour and words wherever something can be created.
extension CreateActionLook on CreateAction {
  IconData get icon => switch (this) {
        CreateAction.invoice => Icons.receipt_long_outlined,
        CreateAction.expense => Icons.payments_outlined,
        CreateAction.proposal => Icons.request_quote_outlined,
        CreateAction.customer => Icons.person_add_alt_outlined,
      };

  /// Same meaning as everywhere: blue in, amber out, teal people.
  Color get color => switch (this) {
        CreateAction.invoice => AppColors.moneyIn,
        CreateAction.expense => AppColors.moneyOut,
        CreateAction.proposal => AppColors.moneyIn,
        CreateAction.customer => AppColors.brandTeal,
      };

  String label(AppLocalizations l) => switch (this) {
        CreateAction.invoice => l.createNewInvoice,
        CreateAction.expense => l.createNewExpense,
        CreateAction.proposal => l.propNew,
        CreateAction.customer => l.createNewCustomer,
      };
}
