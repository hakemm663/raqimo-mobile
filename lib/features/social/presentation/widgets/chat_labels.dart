import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_card.dart';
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
      'attachment' => l.chatKindAttachment,
      'template' => l.chatKindTemplate,
      'product' => l.chatKindProduct,
      'order' => l.chatKindOrder,
      _ => l.chatKindOther,
    };

/// Why a message did not go. Meta's own words about its review say nothing to
/// the owner.
String sendFailureText(AppLocalizations l, Failure f, ChatPlatform platform) =>
    f is ServerFailure && blockedByMeta(f.userMessage) ? l.cardBlocked(platform.label) : failureText(l, f);

String appointmentLabel(AppLocalizations l, AppointmentState state) => switch (state) {
      AppointmentState.requested => l.cardApptRequested,
      AppointmentState.confirmed => l.cardApptConfirmed,
      AppointmentState.declined => l.cardApptDeclined,
      AppointmentState.cancelled => l.cardApptCancelled,
    };

/// The last message in a list. The server stores "[image]" or "[other]" for a
/// message without text, and plain English for what Instagram hides.
String previewLabel(AppLocalizations l, String text) {
  if (text.startsWith('Instagram card (')) return l.chatKindCard;
  if (text.startsWith('This message was unsent.')) return l.chatKindUnsent;
  for (final AppointmentState state in AppointmentState.values) {
    final String word = state == AppointmentState.requested ? 'request' : state.name;
    if (text.startsWith('📅 Appointment $word')) return appointmentLabel(l, state);
  }
  final RegExpMatch? kind = RegExp(r'^\[([a-z]+)\]$').firstMatch(text.trim());
  return kind == null ? text : kindLabel(l, kind[1]!);
}

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// The day for a chat header or an old chat; [time] for one from today.
String chatDay(AppLocalizations l, DateTime at, {bool time = false}) {
  final DateTime now = DateTime.now();
  if (sameDay(at, now)) return time ? formatTime(at) : l.today;
  if (sameDay(at, DateTime(now.year, now.month, now.day - 1))) return l.crmYesterday;
  return at.year == now.year ? formatDayMonth(at) : formatDate(at);
}
