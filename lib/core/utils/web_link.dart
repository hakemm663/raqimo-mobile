import 'package:url_launcher/url_launcher.dart';

/// The address when it is safe to open, or null. Links come from the server, from customers'
/// messages and from AI answers, so only a normal https address passes: no `intent:`, `file:`
/// or `tel:`, no plain http, and no `https://bank.com@other.site` that looks like another site.
Uri? safeWebUri(String url) {
  final Uri? uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.isScheme('https') || uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
  return uri;
}

/// Opens [url] outside the app, or [inApp] in the browser sheet. False when it was
/// refused or nothing could open it. Never throws.
Future<bool> openWebLink(String url, {bool inApp = false}) async {
  final Uri? uri = safeWebUri(url);
  if (uri == null) return false;
  try {
    return await launchUrl(uri, mode: inApp ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
