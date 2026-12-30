/// When and how Raqimo reminds customers of an unpaid invoice by itself.
class ReminderSettings {
  const ReminderSettings({
    required this.enabled,
    required this.days,
    required this.email,
    required this.whatsapp,
    required this.arabic,
    required this.whatsappReady,
  });

  /// The most days the server takes.
  static const int maxDays = 8;

  final bool enabled;

  /// Counted from the due date: -3 is three days before, 0 the day itself, 7 a
  /// week late.
  final Set<int> days;
  final bool email;
  final bool whatsapp;

  /// The language customers read.
  final bool arabic;

  /// A number and an approved message are chosen; without them WhatsApp cannot be used.
  final bool whatsappReady;

  bool get valid => days.isNotEmpty && days.length <= maxDays && (email || whatsapp) && (!whatsapp || whatsappReady);

  ReminderSettings copyWith({bool? enabled, Set<int>? days, bool? email, bool? whatsapp, bool? arabic}) =>
      ReminderSettings(
        enabled: enabled ?? this.enabled,
        days: days ?? this.days,
        email: email ?? this.email,
        whatsapp: whatsapp ?? this.whatsapp,
        arabic: arabic ?? this.arabic,
        whatsappReady: whatsappReady,
      );
}

enum ReminderOutcome { waiting, sent, failed, skipped }

/// One reminder of the log, as the server recorded it.
typedef ReminderEntry = ({
  String id,
  String invoiceId,
  String invoiceNumber,
  String? customerName,
  bool whatsapp,
  ReminderOutcome outcome,

  /// Skipped: the customer has no e-mail or phone.
  bool noAddress,
  DateTime at,
});

typedef PaymentReminders = ({ReminderSettings settings, List<ReminderEntry> log});
