import '../../../orders/domain/entities/order.dart' show OrderStatus;
import 'chat_card.dart';

enum ChatPlatform {
  whatsapp('WhatsApp'),
  messenger('Messenger'),
  instagram('Instagram');

  const ChatPlatform(this.label);
  final String label;

  static ChatPlatform of(String? api) => values.firstWhere((ChatPlatform p) => p.name == api, orElse: () => whatsapp);

  /// What Meta accepts as a reaction there.
  List<String> get reactions => switch (this) {
        whatsapp => const <String>['👍', '❤️', '😂', '😮', '😢', '🙏'],
        messenger => const <String>['❤️', '😆', '😮', '😢', '😠', '👍'],
        instagram => const <String>['❤️'],
      };
}

/// What Meta lets the business send now.
enum ReplyRule {
  /// Within a day of the customer's last message.
  open,

  /// Messenger and Instagram: a person may still answer for seven days.
  personOnly,

  /// WhatsApp after a day: only an approved template.
  templateOnly,

  /// Nothing until the customer writes again.
  closed;

  bool get canWrite => this == open || this == personOnly;
}

class Chat {
  const Chat({
    required this.id,
    required this.platform,
    required this.name,
    required this.isOpen,
    required this.windowOpen,
    this.unread = 0,
    this.preview,
    this.lastAt,
    this.waitingMinutes,
    this.windowClosesAt,
    this.personUntil,
    this.assigneeId,
    this.aiPaused = false,
    this.aiOn = false,
    this.needsPerson = false,
    this.handoffReason,
    this.customerId,
    this.channelName,
    this.photoUrl,
    this.phone,
    this.hasCatalogue = false,
  });

  final String id;
  final ChatPlatform platform;

  /// Null when neither Meta nor the contact has one.
  final String? name;
  final bool isOpen;
  final int unread;
  final String? preview;
  final DateTime? lastAt;

  /// Since the customer wrote and nobody answered; null when nobody waits.
  final int? waitingMinutes;

  /// The server says so; it is never worked out from the clock here.
  final bool windowOpen;
  final DateTime? windowClosesAt;
  final DateTime? personUntil;
  final String? assigneeId;
  final bool aiPaused;

  /// The channel drafts or sends AI replies.
  final bool aiOn;

  /// The assistant handed this chat to the team.
  final bool needsPerson;
  final String? handoffReason;
  final String? customerId;

  /// The WhatsApp number shows the shop's products.
  final bool hasCatalogue;

  /// WhatsApp without a catalogue takes one message per product.
  int get maxProducts => platform == ChatPlatform.whatsapp && !hasCatalogue ? 5 : 10;
  final String? channelName;

  /// Their profile photo. WhatsApp never gives one.
  final String? photoUrl;
  final String? phone;

  Chat withPhoto(String? url) => Chat(
        id: id,
        platform: platform,
        name: name,
        isOpen: isOpen,
        windowOpen: windowOpen,
        unread: unread,
        preview: preview,
        lastAt: lastAt,
        waitingMinutes: waitingMinutes,
        windowClosesAt: windowClosesAt,
        personUntil: personUntil,
        assigneeId: assigneeId,
        aiPaused: aiPaused,
        aiOn: aiOn,
        needsPerson: needsPerson,
        handoffReason: handoffReason,
        customerId: customerId,
        channelName: channelName,
        phone: phone,
        photoUrl: url ?? photoUrl,
      );

  ReplyRule rule(DateTime now) => windowOpen
      ? ReplyRule.open
      : platform == ChatPlatform.whatsapp
          ? ReplyRule.templateOnly
          : personUntil != null && personUntil!.isAfter(now)
              ? ReplyRule.personOnly
              : ReplyRule.closed;
}

enum ChatAuthor { customer, team, ai }

enum MessageStatus { received, suggestion, sending, sent, delivered, read, failed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.author,
    required this.kind,
    required this.status,
    required this.at,
    this.text,
    this.mediaUrl,
    this.templateName,
    this.reaction,
    this.customerReaction,
    this.error,
    this.card,
    this.asked,
  });

  final String id;
  final ChatAuthor author;

  /// text, image, sticker, video, audio, document, location, template, other.
  final String kind;
  final MessageStatus status;
  final DateTime at;
  final String? text;
  final String? mediaUrl;
  final String? templateName;

  /// Ours on their message, and theirs on ours.
  final String? reaction;
  final String? customerReaction;
  final String? error;

  /// Drawn instead of the words.
  final ChatCard? card;
  final AskedProduct? asked;

  /// Drawn by Meta, with nothing in it to copy or answer to here.
  bool get isMetaCard => card is AppointmentCard || card is HiddenCard || card is UnsentCard;

  bool get isPicture => mediaUrl != null && (kind == 'image' || kind == 'sticker');
}

/// One page of a chat, oldest message first. [oldest] is where the page above
/// it starts; [hasMore] says there is one.
typedef ChatThread = ({Chat chat, List<ChatMessage> messages, bool hasMore, DateTime? oldest});

enum ChatFilter { open, waiting, unread, mine, unassigned, done }

/// The connected channels, and whether the AI can suggest replies.
typedef InboxSetup = ({bool connected, bool aiReady, List<String> broken});

/// An order of this customer that can be sent in the chat.
typedef ChatOrder = ({String id, String number, OrderStatus status, double total, String currency});

typedef SavedReply = ({String id, String shortcut, String text});

class ChatTemplate {
  const ChatTemplate({required this.name, required this.language, required this.body, required this.blanks});
  final String name;
  final String language;
  final String body;

  /// How many {{1}}, {{2}}… to fill in.
  final int blanks;

  String filled(List<String> values) => body.replaceAllMapped(RegExp(r'\{\{(\d+)\}\}'), (Match m) {
        final int i = int.parse(m[1]!) - 1;
        return i < values.length && values[i].trim().isNotEmpty ? values[i].trim() : m[0]!;
      });
}

typedef ChatPhoto = ({List<int> bytes, String contentType, String fileName});
