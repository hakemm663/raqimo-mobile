/// Where an order is. Names match the server.
enum OrderStatus {
  draft,
  confirmed,
  fulfilling,
  ready,
  dispatched,
  delivered,
  cancelled;

  /// The usual next step, or null when the order is closed. The server also
  /// lets a ready order go out for delivery first.
  OrderStatus? get next => switch (this) {
        draft => confirmed,
        confirmed => fulfilling,
        fulfilling => ready,
        ready || dispatched => delivered,
        delivered || cancelled => null,
      };

  bool get canCancel => next != null;

  /// Waiting on the team: exactly what Home counts as "orders to prepare".
  bool get isToPrepare => this == confirmed || this == fulfilling || this == ready;

  /// Only a live order can be invoiced.
  bool get canInvoice => this != draft && this != cancelled;
}

enum OrderChannel { manual, pos, online, social, whatsapp }

class OrderItem {
  const OrderItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.productId,
  });

  /// Null for a line typed by hand, or when the product was deleted.
  final String? productId;
  final String description;

  /// Can be a part, such as 1.5 kg.
  final double quantity;
  final double unitPrice;
  final double total;
}

class CommerceOrder {
  const CommerceOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.createdAt,
    this.channel = OrderChannel.manual,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.invoiceId,
    this.currency = 'EGP',
    this.notes,
    this.items = const <OrderItem>[],
  });

  final String id;
  final String orderNumber;
  final OrderStatus status;
  final OrderChannel channel;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? invoiceId;
  final double total;
  final String currency;
  final String? notes;
  final List<OrderItem> items;
  final DateTime createdAt;

  /// An order is invoiced once.
  bool get needsInvoice => invoiceId == null && status.canInvoice;
}

/// The lists a person can look at.
enum OrdersView {
  toPrepare(<OrderStatus>[OrderStatus.confirmed, OrderStatus.fulfilling, OrderStatus.ready]),
  onTheWay(<OrderStatus>[OrderStatus.dispatched]),
  drafts(<OrderStatus>[OrderStatus.draft]),
  delivered(<OrderStatus>[OrderStatus.delivered]),
  cancelled(<OrderStatus>[OrderStatus.cancelled]),
  all(<OrderStatus>[]);

  const OrdersView(this.statuses);

  /// Empty means every status.
  final List<OrderStatus> statuses;

  /// A closed list can hold years of sales, so it comes in pages. Open work
  /// always comes whole: an old order must not hide.
  bool get isPaged => this == delivered || this == cancelled || this == all;
}
