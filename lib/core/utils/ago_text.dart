import '../../l10n/app_localizations.dart';
import 'money_formatter.dart';

/// How long ago in a few letters ("5m", "3h", "2d"), the date after a week.
String agoText(AppLocalizations l, DateTime at) {
  final Duration d = DateTime.now().difference(at);
  if (d.inMinutes < 1) return l.timeAgoNow;
  if (d.inMinutes < 60) return localDigits(l.timeAgoMinutes(d.inMinutes));
  if (d.inHours < 24) return localDigits(l.timeAgoHours(d.inHours));
  if (d.inDays < 7) return localDigits(l.timeAgoDays(d.inDays));
  return formatDayMonth(at);
}
