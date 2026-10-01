import 'package:flutter/material.dart';
import '../../../../core/l10n/tr.dart';
import '../../../../core/theme/app_colors.dart';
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

  (String, String) get _label => switch (status) {
        InvoiceStatus.draft => ('Draft', 'مسودة'),
        InvoiceStatus.sent => ('Sent', 'مُصدرة'),
        InvoiceStatus.partial => ('Partly paid', 'مدفوعة جزئيًا'),
        InvoiceStatus.paid => ('Paid', 'مدفوعة'),
        InvoiceStatus.overdue => ('Overdue', 'متأخرة'),
        InvoiceStatus.cancelled => ('Cancelled', 'ملغاة'),
        InvoiceStatus.voided => ('Void', 'ملغاة'),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.tr(_label.$1, _label.$2),
        style: TextStyle(color: _color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
