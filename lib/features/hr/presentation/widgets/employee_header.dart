import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/employee.dart';
import 'employee_section.dart';

/// Avatar, name, role, employee code, shift, start date and status.
class EmployeeHeader extends StatelessWidget {
  const EmployeeHeader({required this.employee, super.key});
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = employeeSoft(context);
    final String role = <String?>[employee.jobTitle, employee.department]
        .where((String? s) => s != null && s.isNotEmpty)
        .join(' · ');
    final List<String> meta = <String>[
      if (employee.employeeCode.isNotEmpty) '#${employee.employeeCode}',
      if (employee.shiftStart != null && employee.shiftEnd != null)
        '${l.empShift}: ${employee.shiftStart}–${employee.shiftEnd}',
      if (employee.startDate != null) l.empStarted(formatDate(employee.startDate!)),
    ];
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          RqAvatar(name: employee.fullName, size: 56),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(isolateText(employee.fullName), style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.xxs),
              Text(role.isEmpty ? l.empUnknown : isolateText(role),
                  style: AppTextStyles.body.copyWith(color: soft)),
            ]),
          ),
          const SizedBox(width: AppSpacing.sm),
          RqStatusBadge(
            label: employee.isArchived ? l.empStatusArchived : l.empStatusActive,
            tone: employee.isArchived ? RqStatusTone.neutral : RqStatusTone.positive,
          ),
        ]),
        if (meta.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(meta.join('   •   '), style: AppTextStyles.caption.copyWith(color: soft)),
        ],
      ]),
    );
  }
}

/// Call, WhatsApp and e-mail: open the phone's own app; send nothing. A tile
/// is hidden when there is no phone or e-mail.
class EmployeeContactRow extends StatelessWidget {
  const EmployeeContactRow({required this.employee, super.key});
  final Employee employee;

  Future<void> _launch(BuildContext context, Uri uri) async {
    bool opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false; // no app on this phone can open it
    }
    if (!opened && context.mounted) AppSnackbar.error(context, AppLocalizations.of(context)!.empCannotOpen);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String phone = (employee.phone ?? '').replaceAll(' ', '');
    final String email = employee.email.trim();
    final List<Widget> tiles = <Widget>[
      if (phone.isNotEmpty) ...<Widget>[
        _ContactTile(Icons.phone_outlined, l.empCall, () => _launch(context, Uri(scheme: 'tel', path: phone))),
        _ContactTile(Icons.chat_outlined, l.empWhatsapp, () => _launch(context, whatsAppUri('', phone: phone))),
      ],
      if (email.isNotEmpty)
        _ContactTile(Icons.mail_outline_rounded, l.empEmail, () => _launch(context, Uri(scheme: 'mailto', path: email))),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: <Widget>[for (final Widget t in tiles) Expanded(child: t)],
      ),
    );
  }
}

/// Icon over its word, like the phone's own contact card: three always fit.
class _ContactTile extends StatelessWidget {
  const _ContactTile(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RqCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          Icon(icon, size: 24, color: AppColors.info),
          const SizedBox(height: AppSpacing.xs),
          Text(label, textAlign: TextAlign.center, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
        ]),
      );
}
