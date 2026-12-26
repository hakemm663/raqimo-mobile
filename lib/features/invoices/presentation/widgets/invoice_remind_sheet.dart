import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice_customer.dart';

/// How the reminder goes out. [whatsapp] is sent by Raqimo from the business
/// number; the others open the phone's own app with the message ready.
enum RemindWay { whatsapp, email, sms }

/// Asks how to reach the customer. The reminder is a real message, so it needs
/// two taps: a way, then Send. Pops a [RemindWay], null when closed.
class InvoiceRemindSheet extends StatefulWidget {
  const InvoiceRemindSheet({required this.customer, super.key});
  final InvoiceCustomer? customer;

  static Future<RemindWay?> show(BuildContext context, InvoiceCustomer? customer) => RqSheet.show<RemindWay>(
        context: context,
        title: AppLocalizations.of(context)!.sendReminderTitle,
        contentPadding: RqSheet.listPadding,
        builder: (_) => InvoiceRemindSheet(customer: customer),
      );

  @override
  State<InvoiceRemindSheet> createState() => _InvoiceRemindSheetState();
}

class _InvoiceRemindSheetState extends State<InvoiceRemindSheet> {
  static String? _filled(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  late final String? _phone = _filled(widget.customer?.phone);
  late final String? _email = _filled(widget.customer?.email);
  late RemindWay? _way = _phone != null
      ? RemindWay.whatsapp
      : _email != null
          ? RemindWay.email
          : null;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? name = _filled(widget.customer?.name);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (name != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
          child: Text(l.invRemindBody(isolateText(name)), style: Theme.of(context).textTheme.bodySmall),
        ),
      _row(
        RemindWay.whatsapp,
        tile: const RqIconTile(svg: 'assets/icons/whatsapp.svg', color: AppColors.positive),
        title: l.empWhatsapp,
        how: _phone == null ? l.invNoPhone : l.invRemindFromYou,
        enabled: _phone != null,
      ),
      const RqRowDivider(startInset: 68),
      _row(
        RemindWay.email,
        tile: const RqIconTile(icon: Icons.mail_outline_rounded, color: AppColors.brandBlue),
        title: l.empEmail,
        how: _email == null ? l.invNoEmail : l.invRemindOpensMail,
        enabled: _email != null,
      ),
      const RqRowDivider(startInset: 68),
      _row(
        RemindWay.sms,
        tile: const RqIconTile(icon: Icons.sms_outlined, color: AppColors.brandTeal),
        title: l.invSms,
        how: _phone == null ? l.invNoPhone : l.invRemindOpensSms,
        enabled: _phone != null,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
        child: RqButton.primary(
          label: l.sendReminderTitle,
          icon: Icons.send_rounded,
          onPressed: _way == null ? null : () => Navigator.of(context).pop(_way),
        ),
      ),
    ]);
  }

  Widget _row(
    RemindWay way, {
    required Widget tile,
    required String title,
    required String how,
    required bool enabled,
  }) =>
      Semantics(
        selected: _way == way,
        child: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: RqListRow(
            leading: tile,
            title: title,
            subtitle: how,
            showChevron: false,
            trailing: enabled
                ? Icon(
                    _way == way ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: _way == way ? AppColors.brandTeal : Theme.of(context).disabledColor,
                  )
                : null,
            onTap: enabled ? () => setState(() => _way = way) : null,
          ),
        ),
      );
}
