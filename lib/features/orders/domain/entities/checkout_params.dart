/// Turns an order into its invoice.
class CheckoutParams {
  const CheckoutParams.paidNow(this.orderId, {required String method}) : paymentMethod = method;
  const CheckoutParams.payLater(this.orderId) : paymentMethod = null;

  final String orderId;

  /// How the customer paid; null when they pay later.
  final String? paymentMethod;
}
