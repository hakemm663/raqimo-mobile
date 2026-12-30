import '../../social/domain/entities/inbox.dart' show ChatPlatform;

export '../../social/domain/entities/inbox.dart' show ChatPlatform;

enum ChannelState { active, disconnected, error }

/// How Raqimo AI answers: not at all, as a draft for a person, or by itself.
enum AiMode { off, suggest, auto }

enum ChannelTrouble { signedOut, permission, locked, notRegistered, other }

/// A WhatsApp number, a page or an Instagram account.
class Channel {
  const Channel({
    required this.id,
    required this.platform,
    required this.name,
    required this.state,
    required this.aiMode,
    this.handle,
    this.trouble,
    this.error,
    this.instructions,
  });
  final String id;
  final ChatPlatform platform;
  final String name;
  final String? handle;
  final ChannelState state;

  /// Set while [state] is an error. [error] has the server's own words.
  final ChannelTrouble? trouble;
  final String? error;
  final AiMode aiMode;
  final String? instructions;

  bool get works => state == ChannelState.active;

  /// Meta's free number sends five messages a day until its name is approved.
  bool get isTestNumber => platform == ChatPlatform.whatsapp && RegExp(r'^\+?1[\s-]*555').hasMatch(handle ?? '');
}

/// [ready] is false while Meta is not set up on the server, [aiReady] while no
/// AI answers there.
typedef ChannelList = ({List<Channel> channels, bool ready, bool aiReady});

const int maxQuestions = 4;
const int maxQuestionLetters = 80;

/// What a new customer can tap instead of typing. [suggested] by language.
typedef FirstQuestions = ({List<String> now, Map<String, List<String>> suggested});

/// The shop's products on a WhatsApp number.
class ChannelCatalogue {
  const ChannelCatalogue({
    required this.number,
    required this.shown,
    required this.products,
    required this.ready,
    required this.withoutPicture,
    required this.withoutPrice,
    required this.listAddress,
    required this.found,
  });

  /// Null when products go as pictures.
  final String? number;

  /// On the WhatsApp profile. Null when Meta does not say.
  final bool? shown;
  final int products;
  final int ready;
  final int withoutPicture;
  final int withoutPrice;

  /// Meta reads the products from here.
  final String listAddress;
  final List<({String id, String name})> found;

  static bool isNumber(String text) => RegExp(r'^\d{5,30}$').hasMatch(text);
}

class Campaign {
  const Campaign({
    required this.name,
    required this.account,
    required this.currency,
    required this.spent,
    required this.reach,
    required this.clicks,
    required this.leads,
    required this.chats,
    required this.costPerLead,
  });
  final String name;
  final String? account;
  final String currency;
  final double spent;
  final int reach;
  final int clicks;

  /// From the forms of the ads.
  final int leads;
  final int chats;

  /// Null without a lead.
  final double? costPerLead;
}

typedef SourceResult = ({String source, int leads, int qualified, double won});

class AdsReport {
  const AdsReport(
      {required this.days,
      required this.connected,
      required this.mayReadAds,
      required this.campaigns,
      required this.sources});
  final int days;
  final bool connected;
  final bool mayReadAds;
  final List<Campaign> campaigns;

  /// What Raqimo counted by itself, also without ads.
  final List<SourceResult> sources;

  int get leads => _sum((Campaign c) => c.leads);
  int get chats => _sum((Campaign c) => c.chats);
  int get clicks => _sum((Campaign c) => c.clicks);
  int _sum(int Function(Campaign) of) => campaigns.fold(0, (int sum, Campaign c) => sum + of(c));

  /// Ad accounts can have different currencies, and those do not add up.
  Map<String, double> get spent {
    final Map<String, double> all = <String, double>{};
    for (final Campaign c in campaigns) {
      all[c.currency] = (all[c.currency] ?? 0) + c.spent;
    }
    return all;
  }
}
