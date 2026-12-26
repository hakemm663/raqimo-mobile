/// What the business is on now (GET /billing/access). The server decides
/// whether it still runs and which limits apply.
class Subscription {
  const Subscription({
    required this.plan,
    required this.isActive,
    this.isTrial = false,
    this.trialDaysLeft,
    this.periodEnd,
    this.cancelAtPeriodEnd = false,
    this.cardLast4,
    this.invoiceLimit,
    this.teamLimit,
  });

  /// The plan that was chosen, also after it ended: trial | free | starter | pro | business.
  final String plan;
  final bool isActive;
  final bool isTrial;
  final int? trialDaysLeft;
  final DateTime? periodEnd;
  final bool cancelAtPeriodEnd;
  final String? cardLast4;

  /// Null means no limit.
  final int? invoiceLimit;
  final int? teamLimit;

  bool get isFree => isActive && !isTrial && plan == 'free';

  /// Bought and running: the page shows what is used, not what to buy.
  bool get isPaid => isActive && !isTrial && !isFree;
}

/// One thing the plan counts. No [limit] means there is none.
typedef PlanUse = ({int used, int? limit});

/// How much of the plan is used. A part that did not load is null and hidden.
class PlanUsage {
  const PlanUsage({this.invoices, this.invoicesReset, this.team, this.aiToday, this.messages});
  final PlanUse? invoices;
  final DateTime? invoicesReset;
  final PlanUse? team;
  final PlanUse? aiToday;

  /// WhatsApp messages sent this month; Meta charges for them, not the plan.
  final int? messages;

  bool get isEmpty => invoices == null && team == null && aiToday == null && messages == null;
}

/// 0 to 1, or null without a limit.
double? useShare(PlanUse u) => switch (u.limit) {
      null => null,
      <= 0 => 1,
      final int limit => (u.used / limit).clamp(0, 1).toDouble(),
    };

typedef Checkout = ({String url, String orderId});

enum CheckoutStatus { pending, paid, failed }
