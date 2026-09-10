/// The business's current subscription state (from GET /billing/subscription).
class Subscription {
  final String plan; // free | pro | business
  final String status; // active | pending | past_due | canceled ...
  final DateTime? currentPeriodEnd;
  final bool cancelAtPeriodEnd;
  final String? cardLast4;
  final String? cardBrand;

  const Subscription({
    required this.plan,
    required this.status,
    this.currentPeriodEnd,
    this.cancelAtPeriodEnd = false,
    this.cardLast4,
    this.cardBrand,
  });

  bool get isPaid => plan != 'free';
  bool get isActive => status == 'active';
}
