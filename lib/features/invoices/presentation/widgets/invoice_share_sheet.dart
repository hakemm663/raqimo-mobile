import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../l10n/app_localizations.dart';

/// Bottom sheet offering WhatsApp / native share / copy-link channels.
class InvoiceShareSheet extends StatelessWidget {
  const InvoiceShareSheet({
    required this.url,
    required this.message,
    required this.onShared,
    this.phone,
    super.key,
  });

  final String url;
  final String message;
  final String? phone;

  /// Called with the channel name after a successful share.
  final Future<void> Function(String channel) onShared;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double bottomClearance = pageBottomPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, bottomClearance),
      child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
              color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 20),
        const Icon(Icons.share_outlined, size: 40, color: AppColors.brand),
        const SizedBox(height: 12),
        Text(l.invoiceLinkForCustomer,
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l.invoiceLinkNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Text(url,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: RaqimoButton.filled(
            onPressed: () async {
              final bool opened = await launchUrl(
                  whatsAppUri(message, phone: phone),
                  mode: LaunchMode.externalApplication);
              if (opened) await onShared('whatsapp');
              if (context.mounted) Navigator.of(context).pop();
            },
            label: l.sendOnWhatsApp,
            icon: const Icon(Icons.chat_outlined, color: Colors.white),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.ios_share),
            label: Text(l.shareEllipsis),
            onPressed: () async {
              final Rect from = shareOrigin(context);
              Navigator.of(context).pop();
              final ShareResult r = await Share.share(message, sharePositionOrigin: from);
              if (r.status == ShareResultStatus.success) await onShared('manual');
            },
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            icon: const Icon(Icons.copy_outlined),
            label: Text(l.tooltipCopyLink),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: url));
              Navigator.of(context).pop();
              AppSnackbar.success(context, l.linkCopied);
            },
          ),
        ),
      ]),
    );
  }
}
