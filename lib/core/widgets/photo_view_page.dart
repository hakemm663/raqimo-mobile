import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui/ui.dart';
import '../../l10n/app_localizations.dart';

/// One photo, full screen. Pinch to read the small print.
class PhotoViewPage extends StatelessWidget {
  const PhotoViewPage({required this.title, required this.image, this.url, super.key});
  final String title;
  final ImageProvider image;

  /// Where it is stored, for a phone that cannot draw this kind of file.
  final String? url;

  /// A PDF opens in the browser, a photo in the app.
  static Future<void> openUrl(BuildContext context, String url, {required String title}) async {
    if (Uri.parse(url).path.toLowerCase().endsWith('.pdf')) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
      return;
    }
    await open(context, NetworkImage(url), title: title, url: url);
  }

  static Future<void> open(BuildContext context, ImageProvider image, {required String title, String? url}) =>
      Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoViewPage(title: title, image: image, url: url),
      ));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: title),
      body: SafeArea(
        child: InteractiveViewer(
          maxScale: 6,
          child: Center(
            child: Image(
              image: image,
              semanticLabel: title,
              frameBuilder: (_, Widget child, int? frame, bool sync) =>
                  frame == null && !sync ? const CircularProgressIndicator.adaptive() : child,
              errorBuilder: (_, __, ___) => RqErrorState(
                title: l.receiptLoadError,
                retryLabel: url == null ? null : l.receiptOpenBrowser,
                onRetry: url == null ? null : () => launchUrl(Uri.parse(url!), mode: LaunchMode.inAppBrowserView),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
