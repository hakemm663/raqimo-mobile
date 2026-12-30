import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/web_link.dart';
import '../../../../l10n/app_localizations.dart';

/// What the app cannot do yet, and where it can be done.
class AccountsWebRow extends StatelessWidget {
  const AccountsWebRow({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      padding: EdgeInsets.zero,
      child: RqListRow(
        leading: const RqIconTile(icon: Icons.open_in_browser_outlined, color: AppColors.brandBlue),
        title: l.accHand,
        subtitle: l.accHandHint,
        onTap: () => openWebLink('https://app.raqmio.com/app/accounts'),
      ),
    );
  }
}
