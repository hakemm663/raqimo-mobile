import 'web_link.dart';

/// Connecting a WhatsApp number, a page or an account happens on the website:
/// Meta refuses to sign people in inside an app's web view, so this opens the
/// phone's own browser sheet.
Future<bool> openMetaConnect() => openWebLink('https://app.raqmio.com/app/social-channels', inApp: true);
