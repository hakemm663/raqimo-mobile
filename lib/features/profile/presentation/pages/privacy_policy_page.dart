import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// The privacy policy, in the app's language.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? quiet = Theme.of(context).textTheme.bodySmall;
    final List<(IconData, String, String)> parts = <(IconData, String, String)>[
      (Icons.folder_open_rounded, l.ppSection1Title, l.ppSection1Body),
      (Icons.settings_suggest_outlined, l.ppSection2Title, l.ppSection2Body),
      (Icons.lock_outline_rounded, l.ppSection3Title, l.ppSection3Body),
      (Icons.hub_outlined, l.ppSection4Title, l.ppSection4Body),
      (Icons.history_rounded, l.ppSection5Title, l.ppSection5Body),
      (Icons.how_to_reg_outlined, l.ppSection6Title, l.ppSection6Body),
      (Icons.child_care_rounded, l.ppSection7Title, l.ppSection7Body),
      (Icons.edit_note_rounded, l.ppSection8Title, l.ppSection8Body),
      (Icons.mail_outline_rounded, l.ppSection9Title, l.ppSection9Body),
    ];
    return Scaffold(
      appBar: RqAppBar(title: l.privacyPolicy),
      body: SelectionArea(
        child: ListView(
          padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
          children: <Widget>[
            Text(l.ppLastUpdated, style: quiet),
            for (final (IconData icon, String title, String body) in parts) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              RqCard(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  RqIconTile(icon: icon, color: AppColors.brandTeal, size: 36),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Semantics(header: true, child: Text(title, style: AppTextStyles.bodyStrong)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(body, style: AppTextStyles.body.copyWith(color: quiet?.color, height: 1.5)),
                    ]),
                  ),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
