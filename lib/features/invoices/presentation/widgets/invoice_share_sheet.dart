import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';

/// The ways the invoice link reaches the customer: WhatsApp, any other app, or
/// a copy.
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

  Future<void> _whatsApp(BuildContext context) async {
    final String failed = AppLocalizations.of(context)!.crmCantCall;
    bool opened = false;
    try {
      opened = await launchUrl(whatsAppUri(message, phone: phone), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (opened) await onShared('whatsapp');
    if (!context.mounted) return;
    Navigator.of(context).pop();
    if (!opened) AppSnackbar.error(context, failed);
  }

  Future<void> _otherApp(BuildContext context) async {
    // Read before the sheet closes, because iPhones need to know where it was.
    final Rect from = shareOrigin(context);
    Navigator.of(context).pop();
    final ShareResult r = await SharePlus.instance.share(ShareParams(text: message, sharePositionOrigin: from));
    if (r.status == ShareResultStatus.success) await onShared('manual');
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    Navigator.of(context).pop();
    AppSnackbar.success(context, AppLocalizations.of(context)!.linkCopied);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
        child: Text(l.invoiceLinkNote, style: Theme.of(context).textTheme.bodySmall),
      ),
      RqListRow(
        leading: const RqIconTile(svg: 'assets/icons/whatsapp.svg', color: AppColors.positive),
        title: l.sendOnWhatsApp,
        onTap: () => _whatsApp(context),
      ),
      const RqRowDivider(startInset: 68),
      RqListRow(
        leading: const RqIconTile(icon: Icons.ios_share_rounded, color: AppColors.brandBlue),
        title: l.invShareApps,
        onTap: () => _otherApp(context),
      ),
      const RqRowDivider(startInset: 68),
      RqListRow(
        leading: const RqIconTile(icon: Icons.link_rounded, color: AppColors.brandTeal),
        title: l.tooltipCopyLink,
        subtitle: '\u2066${url.replaceFirst('https://', '')}\u2069',
        showChevron: false,
        trailing: const Icon(Icons.copy_rounded, size: 20),
        onTap: () => _copy(context),
      ),
    ]);
  }
}
