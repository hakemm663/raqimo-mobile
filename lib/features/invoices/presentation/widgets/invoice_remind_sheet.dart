import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../../l10n/app_localizations.dart';

/// Bottom sheet that asks the user which channel to use before sending a
/// reminder. The reminder reaches a real customer, so it must never fire
/// without an explicit channel selection and confirmation.
///
/// Returns the chosen channel string ('whatsapp' | 'email' | 'sms'), or null
/// if the user cancelled.
class InvoiceRemindSheet extends StatefulWidget {
  const InvoiceRemindSheet({super.key});

  @override
  State<InvoiceRemindSheet> createState() => _InvoiceRemindSheetState();
}

class _InvoiceRemindSheetState extends State<InvoiceRemindSheet> {
  String? _channel;

  static const List<_ChannelOption> _options = <_ChannelOption>[
    _ChannelOption(
      value: 'whatsapp',
      icon: Icons.chat_outlined,
      color: AppColors.whatsApp,
    ),
    _ChannelOption(
      value: 'email',
      icon: Icons.email_outlined,
      color: AppColors.brand,
    ),
    _ChannelOption(
      value: 'sms',
      icon: Icons.sms_outlined,
      color: AppColors.brandBlue,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double bottomClearance = pageBottomPadding(context);
    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, bottomClearance),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 20),
        const Icon(Icons.notifications_active_outlined,
            size: 36, color: AppColors.brand),
        const SizedBox(height: 12),
        Text(l.sendReminderTitle,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(l.sendReminderSubtitle,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center),
        const SizedBox(height: 20),
        for (final _ChannelOption opt in _options) ...<Widget>[
          _ChannelTile(
            option: opt,
            selected: _channel == opt.value,
            label: _label(context, opt.value),
            onTap: () => setState(() => _channel = opt.value),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        RaqimoButton.filled(
          onPressed: _channel == null
              ? null
              : () => Navigator.of(context).pop(_channel),
          label: l.sendReminderTitle,
        ),
      ]),
    );
  }

  String _label(BuildContext context, String channel) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return switch (channel) {
      'whatsapp' => l.sendViaWhatsApp,
      'email' => l.sendViaEmail,
      'sms' => l.sendViaSms,
      _ => channel,
    };
  }
}

class _ChannelOption {
  const _ChannelOption({required this.value, required this.icon, required this.color});
  final String value;
  final IconData icon;
  final Color color;
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({
    required this.option,
    required this.selected,
    required this.label,
    required this.onTap,
  });
  final _ChannelOption option;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? option.color.withValues(alpha: 0.12)
              : (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? option.color : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(children: <Widget>[
          Icon(option.icon, color: option.color, size: 22),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : null))),
          if (selected)
            Icon(Icons.check_circle_rounded, color: option.color, size: 20),
        ]),
      ),
    );
  }
}
