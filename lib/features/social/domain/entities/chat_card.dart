/// A message that is more than words: a card of Instagram or Messenger.
sealed class ChatCard {
  const ChatCard();
}

enum AppointmentState { requested, confirmed, declined, cancelled }

/// Messenger tells everything about an appointment.
class AppointmentCard extends ChatCard {
  const AppointmentCard({required this.state, required this.start, this.end});
  final AppointmentState state;
  final DateTime start;
  final DateTime? end;
}

/// Instagram and Messenger say that a card came, never what is in it.
class HiddenCard extends ChatCard {
  const HiddenCard();
}

/// Taken back by the person who sent it.
class UnsentCard extends ChatCard {
  const UnsentCard();
}

/// The number, ready for WhatsApp and a call, when [text] is a phone number and
/// nothing else. Egyptian numbers get their country code.
String? phoneIn(String? text) {
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  final String raw = (text ?? '').trim().replaceAllMapped(RegExp('[$arabic]'), (Match m) => '${arabic.indexOf(m[0]!)}');
  if (!RegExp(r'^\+?[\d\s()-]{10,20}$').hasMatch(raw)) return null;
  final String digits = raw.replaceAll(RegExp(r'\D'), '');
  if (RegExp(r'^01[0125]\d{8}$').hasMatch(digits)) return '20${digits.substring(1)}';
  if (RegExp(r'^201[0125]\d{8}$').hasMatch(digits)) return digits;
  return raw.startsWith('+') && digits.length >= 10 && digits.length <= 15 ? digits : null;
}

/// Meta does not let Raqimo answer this customer until its review is done. The
/// business itself still can, in Meta's own app.
bool blockedByMeta(String? error) => error?.contains('App Review') ?? false;
