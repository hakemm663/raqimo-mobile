import 'order.dart';

class NewOrderLine {
  const NewOrderLine(
      {required this.productId, required this.name, required this.unitPrice, this.quantity = 1, this.max});

  /// Null for a line that is not one of the shop's products.
  final String? productId;
  final String name;
  final double unitPrice;
  final int quantity;

  /// Most that can be sold from stock; null when there is no limit.
  final int? max;

  double get total => unitPrice * quantity;

  NewOrderLine withQuantity(int q) =>
      NewOrderLine(productId: productId, name: name, unitPrice: unitPrice, quantity: q, max: max);
}

class CreateOrderParams {
  const CreateOrderParams({
    required this.lines,
    required this.currency,
    this.customerId,
    this.channel = OrderChannel.manual,
    this.confirmNow = true,
    this.notes = '',
  });

  final List<NewOrderLine> lines;
  final String currency;
  final String? customerId;
  final OrderChannel channel;

  /// A confirmed order takes its products out of stock; a draft does not.
  final bool confirmNow;
  final String notes;

  double get total => lines.fold(0, (double sum, NewOrderLine l) => sum + l.total);

  /// Equal for two tries at the same order.
  String get content => <Object?>[
        for (final NewOrderLine l in lines) ...<Object?>[l.productId, l.quantity, l.unitPrice],
        currency,
        customerId,
        channel.name,
        confirmNow,
        notes.trim(),
      ].join('|');
}

/// Adds one of [line], or one more when the product is already in the order.
List<NewOrderLine> addLine(List<NewOrderLine> lines, NewOrderLine line) {
  if (!lines.any((NewOrderLine l) => l.productId == line.productId)) return <NewOrderLine>[...lines, line];
  return <NewOrderLine>[
    for (final NewOrderLine l in lines)
      l.productId == line.productId && (l.max == null || l.quantity < l.max!) ? l.withQuantity(l.quantity + 1) : l,
  ];
}
