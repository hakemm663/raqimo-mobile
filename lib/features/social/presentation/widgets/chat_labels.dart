import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inbox.dart';

String chatFilterLabel(AppLocalizations l, ChatFilter f) => switch (f) {
      ChatFilter.open => l.chatOpen,
      ChatFilter.waiting => l.chatWaiting,
      ChatFilter.unread => l.chatUnread,
      ChatFilter.mine => l.chatMine,
      ChatFilter.unassigned => l.chatUnassigned,
      ChatFilter.done => l.chatDone,
    };

/// "12 min", "3 h", "2 d".
String waitLabel(AppLocalizations l, int minutes) => localDigits(minutes < 60
    ? l.chatMinutes(minutes)
    : minutes < 1440
        ? l.chatHours(minutes ~/ 60)
        : l.chatDays(minutes ~/ 1440));

String kindLabel(AppLocalizations l, String kind) => switch (kind) {
      'image' => l.chatPhoto,
      'video' => l.chatKindVideo,
      'audio' => l.chatKindAudio,
      'document' => l.chatKindFile,
      'location' => l.chatKindLocation,
      'sticker' => l.chatKindSticker,
      _ => l.chatKindOther,
    };

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// The day for a chat header or an old chat; [time] for one from today.
String chatDay(AppLocalizations l, DateTime at, {bool time = false}) {
  final DateTime now = DateTime.now();
  if (sameDay(at, now)) return time ? formatTime(at) : l.today;
  if (sameDay(at, DateTime(now.year, now.month, now.day - 1))) return l.crmYesterday;
  return at.year == now.year ? formatDayMonth(at) : formatDate(at);
}
