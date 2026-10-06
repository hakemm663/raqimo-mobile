import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice_status.dart';

class InvoiceStatusChip extends StatelessWidget {
  const InvoiceStatusChip({required this.status, super.key});

  final InvoiceStatus status;

  Color get _color => switch (status) {
        InvoiceStatus.paid => AppColors.positive,
        InvoiceStatus.overdue => AppColors.negative,
        InvoiceStatus.partial => AppColors.warning,
        InvoiceStatus.sent => AppColors.info,
        InvoiceStatus.draft ||
        InvoiceStatus.cancelled ||
        InvoiceStatus.voided =>
          AppColors.darkTextSecondary,
      };

  String _label(AppLocalizations l) => switch (status) {
        InvoiceStatus.draft => l.statusDraft,
        InvoiceStatus.sent => l.statusSent,
        InvoiceStatus.partial => l.statusPartlyPaid,
        InvoiceStatus.paid => l.statusPaid,
        InvoiceStatus.overdue => l.statusOverdue,
        InvoiceStatus.cancelled => l.statusCancelled,
        InvoiceStatus.voided => l.statusVoided,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _label(l),
        style: TextStyle(color: _color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
