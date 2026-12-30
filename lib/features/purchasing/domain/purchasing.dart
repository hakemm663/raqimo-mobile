/// Something that runs low, and what to do about it.
class BuySuggestion {
  const BuySuggestion({
    required this.productId,
    required this.name,
    required this.free,
    required this.onOrder,
    required this.perDay,
    required this.leadDays,
    required this.quantity,
    this.daysLeft,
    this.supplierId,
    this.supplierName,
    this.unitCost,
  });
  final String productId;
  final String name;

  /// On the shelf and not held for somebody.
  final double free;
  final double onOrder;
  final double perDay;
  final int leadDays;
  final double quantity;

  /// Null when nothing was sold in four weeks, so nobody can say.
  final double? daysLeft;
  final String? supplierId;
  final String? supplierName;
  final double? unitCost;

  /// It is gone before a new delivery can be here.
  bool get isLate => daysLeft != null && daysLeft! <= leadDays;
}

class Supplier {
  const Supplier({
    required this.id,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.paymentTerms,
    this.products = const <SupplierProduct>[],
  });
  final String id;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? paymentTerms;

  /// Only when one supplier was asked for.
  final List<SupplierProduct> products;
}

class SupplierProduct {
  const SupplierProduct({required this.productId, required this.name, required this.unitCost, required this.leadDays});
  final String productId;
  final String name;
  final double unitCost;
  final int leadDays;
}

typedef SupplierDraft = ({String name, String contactName, String phone, String email, String paymentTerms});

/// Names match the server, except that `part_received` is [partReceived].
enum PurchaseStatus {
  draft,
  approved,
  sent,
  partReceived,
  received,
  cancelled;

  bool get canReceive => this == approved || this == sent || this == partReceived;
  bool get canCancel => this == draft || this == approved || this == sent;
  bool get isOpen => canReceive || this == draft;
}

class PurchaseLine {
  const PurchaseLine({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitCost,
    this.productId,
    this.received = 0,
    this.rejected = 0,
  });
  final String id;
  final String? productId;
  final String name;
  final double quantity;
  final double unitCost;
  final double received;

  /// Arrived damaged: written down, never in stock, so it is still expected.
  final double rejected;

  double get total => quantity * unitCost;
  double get left => quantity > received ? quantity - received : 0;
}

/// One delivery that was counted.
typedef PurchaseReceipt = ({DateTime at, double good, double bad});

class PurchaseOrder {
  const PurchaseOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.currency,
    required this.createdAt,
    this.supplierName,
    this.supplierPhone,
    this.reason,
    this.expectedOn,
    this.lines = const <PurchaseLine>[],
    this.receipts = const <PurchaseReceipt>[],
  });
  final String id;
  final String number;
  final PurchaseStatus status;
  final String currency;
  final DateTime createdAt;
  final String? supplierName;
  final String? supplierPhone;
  final String? reason;
  final DateTime? expectedOn;
  final List<PurchaseLine> lines;
  final List<PurchaseReceipt> receipts;

  double get total => lines.fold<double>(0, (double sum, PurchaseLine l) => sum + l.total);

  bool isLate(DateTime today) =>
      status.canReceive && expectedOn != null && expectedOn!.isBefore(DateTime(today.year, today.month, today.day));
}

typedef PurchaseDraftLine = ({String productId, String name, double quantity, double unitCost});
typedef PurchaseDraft = ({String? supplierId, DateTime? expectedOn, List<PurchaseDraftLine> lines});

/// What came of one line.
class ReceiveLine {
  const ReceiveLine({required this.itemId, required this.good, required this.bad, this.expiry});
  final String itemId;
  final double good;
  final double bad;
  final DateTime? expiry;

  bool get isEmpty => good <= 0 && bad <= 0;
}

/// [again]: this delivery had arrived at the server before.
typedef Received = ({PurchaseOrder order, bool again});
