import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/payslip.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// Payslips: month, net and whether it is paid.
class EmployeePayslipsTab extends StatelessWidget {
  const EmployeePayslipsTab({required this.section, super.key});
  final Section<List<Payslip>> section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return employeeSectionBody<Payslip>(
      context,
      section,
      emptyText: l.empNoPayslips,
      retryTab: EmployeeTab.payslips,
      isEmpty: (List<Payslip> v) => v.isEmpty,
      content: (List<Payslip> v) => RqCard(
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          for (final (int i, Payslip p) in v.indexed) ...<Widget>[
            if (i > 0) const RqRowDivider(),
            _Row(payslip: p),
          ],
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.payslip});
  final Payslip payslip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = employeeSoft(context);
    final List<String> parts = payslip.periodMonth.split('-');
    final String month = parts.length == 2
        ? formatMonth(DateTime(int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 1))
        : payslip.periodMonth;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(month, style: AppTextStyles.bodyStrong),
            const SizedBox(height: AppSpacing.xxs),
            Text('${l.empNet} ${formatMoney(payslip.net.toDouble())}',
                style: AppTextStyles.caption.copyWith(color: soft)),
          ]),
        ),
        const SizedBox(width: AppSpacing.sm),
        RqStatusBadge(
          label: payslip.isPaid ? l.statusPaid : l.empPayslipUnpaid,
          tone: payslip.isPaid ? RqStatusTone.positive : RqStatusTone.neutral,
        ),
      ]),
    );
  }
}
