/// Where a deal stands. [chance] is what the server uses when nobody set one.
enum DealStage {
  fresh('new', 10),
  qualified('qualified', 25),
  proposal('proposal', 50),
  negotiation('negotiation', 75),
  won('won', 100),
  lost('lost', 0);

  const DealStage(this.api, this.chance);
  final String api;
  final int chance;

  bool get isOpen => this != won && this != lost;

  /// The step after this one; null when the deal is closed.
  DealStage? get next => isOpen ? values[index + 1] : null;

  static const List<DealStage> open = <DealStage>[fresh, qualified, proposal, negotiation];

  static DealStage of(String? api) => values.firstWhere((DealStage s) => s.api == api, orElse: () => fresh);
}

class Deal {
  const Deal({
    required this.id,
    required this.title,
    required this.value,
    required this.currency,
    required this.stage,
    required this.probability,
    this.expectedClose,
    this.wonAt,
    this.source,
    this.ownerId,
    this.invoiceId,
    this.lostReason,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.companyId,
    this.companyName,
  });

  final String id;
  final String title;
  final double value;
  final String currency;
  final DealStage stage;

  /// 0–100.
  final int probability;

  /// A day, without a time.
  final DateTime? expectedClose;
  final DateTime? wonAt;
  final String? source;
  final String? ownerId;
  final String? invoiceId;
  final String? lostReason;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? companyId;
  final String? companyName;

  /// The value times the chance to win it.
  double get weighted => value * probability / 100;

  /// Still open although the day it should have closed has passed.
  bool isLate(DateTime now) =>
      stage.isOpen && expectedClose != null && expectedClose!.isBefore(DateTime(now.year, now.month, now.day));
}

/// The numbers over the deal list. Amounts add up only deals in [currency];
/// the others are counted in [otherCurrencies].
class Pipeline {
  Pipeline(List<Deal> deals, {required String currency, required DateTime now}) {
    for (final Deal d in deals) {
      counts[d.stage] = (counts[d.stage] ?? 0) + 1;
      if (d.isLate(now)) late += 1;
      final bool wonNow = d.stage == DealStage.won && d.wonAt?.year == now.year && d.wonAt?.month == now.month;
      if (!d.stage.isOpen && !wonNow) continue;
      if (d.currency != currency) {
        otherCurrencies += 1;
      } else if (wonNow) {
        wonThisMonth += d.value;
      } else {
        open += d.value;
        expected += d.weighted;
      }
    }
  }

  final Map<DealStage, int> counts = <DealStage, int>{};
  double open = 0;
  double expected = 0;
  double wonThisMonth = 0;
  int late = 0;
  int otherCurrencies = 0;
}

/// Late deals first, then by the day they should close, then the rest as the
/// server sent them (newest change first).
List<Deal> dealsInOrder(Iterable<Deal> deals) {
  final List<Deal> all = deals.toList();
  final List<Deal> dated = <Deal>[
    for (final Deal d in all)
      if (d.stage.isOpen && d.expectedClose != null) d
  ]..sort((Deal a, Deal b) => a.expectedClose!.compareTo(b.expectedClose!));
  return <Deal>[
    ...dated,
    for (final Deal d in all)
      if (!d.stage.isOpen || d.expectedClose == null) d
  ];
}

/// What moving a deal did. A won deal can start a project with tasks.
typedef DealMove = ({Deal deal, int tasksCreated, bool projectCreated});

/// What the deal form sends.
class DealDraft {
  const DealDraft(
      {required this.title,
      required this.customerId,
      required this.value,
      this.companyId,
      this.expectedClose,
      this.probability});
  final String title;
  final String customerId;
  final String? companyId;
  final double value;
  final DateTime? expectedClose;

  /// Null leaves it to the stage.
  final int? probability;
}

enum ActivityKind {
  call('call'),
  whatsapp('whatsapp'),
  meeting('meeting'),
  email('email'),
  note('note'),
  followUp('follow_up');

  const ActivityKind(this.api);
  final String api;

  static ActivityKind of(String? api) => values.firstWhere((ActivityKind k) => k.api == api, orElse: () => note);
}

/// Something that happened with a customer, or that should ([doneAt] is null).
class CrmActivity {
  const CrmActivity({
    required this.id,
    required this.kind,
    required this.title,
    required this.createdAt,
    this.body,
    this.dueAt,
    this.doneAt,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.dealId,
    this.dealTitle,
    this.companyName,
    this.assigneeId,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String? body;
  final DateTime createdAt;
  final DateTime? dueAt;
  final DateTime? doneAt;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? dealId;
  final String? dealTitle;
  final String? companyName;
  final String? assigneeId;
}

/// The step that comes first; null when nothing is planned.
CrmActivity? nextStep(List<CrmActivity> activities) {
  CrmActivity? first;
  for (final CrmActivity a in activities) {
    if (a.doneAt == null && a.dueAt != null && (first == null || a.dueAt!.isBefore(first.dueAt!))) first = a;
  }
  return first;
}

/// Open follow-ups by urgency, each list with the earliest first. One without a
/// date goes last in [upcoming].
class FollowUps {
  FollowUps(List<CrmActivity> open, DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);
    final List<CrmActivity> dated = <CrmActivity>[
      for (final CrmActivity a in open)
        if (a.dueAt != null) a
    ]..sort((CrmActivity a, CrmActivity b) => a.dueAt!.compareTo(b.dueAt!));
    for (final CrmActivity a in dated) {
      (a.dueAt!.isBefore(today)
              ? overdue
              : a.dueAt!.isBefore(tomorrow)
                  ? this.today
                  : upcoming)
          .add(a);
    }
    upcoming.addAll(open.where((CrmActivity a) => a.dueAt == null));
  }

  final List<CrmActivity> overdue = <CrmActivity>[];
  final List<CrmActivity> today = <CrmActivity>[];
  final List<CrmActivity> upcoming = <CrmActivity>[];
}

/// Who an activity is about.
typedef ActivityLink = ({String? customerId, String? dealId, String? companyId});

enum Lifecycle {
  lead('lead'),
  prospect('prospect'),
  customer('customer'),
  inactive('inactive');

  const Lifecycle(this.api);
  final String api;

  static Lifecycle of(String? api) => values.firstWhere((Lifecycle l) => l.api == api, orElse: () => customer);
}

enum LeadStatus {
  fresh('new'),
  contacted('contacted'),
  qualified('qualified'),
  unqualified('unqualified');

  const LeadStatus(this.api);
  final String api;

  static LeadStatus of(String? api) => values.firstWhere((LeadStatus s) => s.api == api, orElse: () => fresh);
}

/// A person the business sells to. A lead and a customer are the same record,
/// so invoices follow a lead that buys.
class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.lifecycle,
    required this.leadStatus,
    required this.createdAt,
    this.phone,
    this.email,
    this.companyId,
    this.company,
    this.source,
    this.ownerId,
    this.estimatedValue,
    this.lastContactedAt,
    this.notes,
  });

  final String id;
  final String name;
  final Lifecycle lifecycle;
  final LeadStatus leadStatus;
  final DateTime createdAt;
  final String? phone;
  final String? email;
  final String? companyId;
  final String? company;
  final String? source;
  final String? ownerId;
  final double? estimatedValue;
  final DateTime? lastContactedAt;
  final String? notes;

  /// New for more than two days and nobody has reached them.
  bool isCold(DateTime now) =>
      lifecycle == Lifecycle.lead &&
      leadStatus == LeadStatus.fresh &&
      lastContactedAt == null &&
      now.difference(createdAt) > const Duration(days: 2);

  bool matches(String text) =>
      <String?>[name, phone, email, company].any((String? s) => s != null && s.toLowerCase().contains(text));
}

/// What the lead form sends.
class LeadDraft {
  const LeadDraft(
      {required this.name, this.phone, this.email, this.company, this.source, this.estimatedValue, this.notes});
  final String name;
  final String? phone;
  final String? email;
  final String? company;
  final String? source;
  final double? estimatedValue;
  final String? notes;
}

/// Where leads come from, as the server stores it.
const List<String> leadSources = <String>[
  'instagram',
  'facebook',
  'whatsapp',
  'tiktok',
  'website',
  'referral',
  'walk_in',
  'phone',
  'event',
  'other',
];
