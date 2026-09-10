import '../../domain/entities/subscription.dart';

class SubscriptionModel extends Subscription {
  const SubscriptionModel({
    required super.plan,
    required super.status,
    super.currentPeriodEnd,
    super.cancelAtPeriodEnd,
    super.cardLast4,
    super.cardBrand,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    final String? end = json['current_period_end'] as String?;
    return SubscriptionModel(
      plan: json['plan'] as String? ?? 'free',
      status: json['status'] as String? ?? 'active',
      currentPeriodEnd: end == null ? null : DateTime.tryParse(end),
      cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
      cardLast4: json['card_last4'] as String?,
      cardBrand: json['card_brand'] as String?,
    );
  }
}
