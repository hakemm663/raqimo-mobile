import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/workspace_entities.dart';

String hrDocumentKind(AppLocalizations l, String category) => switch (category) {
      'contract' => l.empDocContract,
      'id' => l.empDocId,
      'certificate' => l.empDocCertificate,
      _ => l.empDocOther,
    };

/// One paper in an employee's file; tapping asks the server for a fresh link.
class HrDocumentRow extends StatelessWidget {
  const HrDocumentRow(this.doc, {required this.onTap, super.key});
  final HrDocument doc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime? until = doc.expiresOn;
    final DateTime now = DateTime.now();
    final bool ended = until != null && until.isBefore(DateTime(now.year, now.month, now.day));
    final String date = until == null ? formatDate(doc.createdAt) : formatDate(until);
    return RqListRow(
      leading: RqIconTile(
        icon: switch (doc.category) {
          'contract' => Icons.description_outlined,
          'id' => Icons.badge_outlined,
          'certificate' => Icons.workspace_premium_outlined,
          _ => Icons.insert_drive_file_outlined,
        },
        color: ended ? AppColors.warning : AppColors.brandBlue,
      ),
      title: isolateText(doc.title),
      subtitle: '${hrDocumentKind(l, doc.category)} · ${switch (until) {
        null => date,
        _ => ended ? l.empDocEnded(date) : l.empDocValidUntil(date),
      }}',
      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
      showChevron: false,
      onTap: onTap,
    );
  }
}
