import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Where the share sheet comes from: the bottom middle of the screen.
///
/// iPads, and iPhones since iOS 26, refuse to share without it: nothing opens.
/// Read it before closing the sheet or page that [context] belongs to.
Rect shareOrigin(BuildContext context) {
  final Size s = MediaQuery.sizeOf(context);
  return Rect.fromCenter(center: Offset(s.width / 2, s.height - 40), width: 40, height: 40);
}

/// Opens the phone's share sheet with [text].
Future<ShareResult> shareText(BuildContext context, String text) =>
    SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: shareOrigin(context)));
