import '../../../products/domain/entities/product.dart';

/// Cents, rounded like the database rounds them.
double money2(double n) => ((n + 1e-9) * 100).round() / 100;

double _rate(double r) => r.clamp(0, 100).toDouble();

class CartLine {
  const CartLine({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.productId,
    this.stockMax,
    this.vatRate,
    this.rxOnly = false,
  });

  factory CartLine.of(Product p) => CartLine(
        description: p.fullName,
        quantity: 1,
        unitPrice: p.unitPrice,
        productId: p.id,
        stockMax: p.cartMax,
        vatRate: p.vatRate,
        rxOnly: p.rxOnly,
      );

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
        description: j['description'] as String,
        quantity: (j['quantity'] as num).toInt(),
        unitPrice: (j['unitPrice'] as num).toDouble(),
        productId: j['productId'] as String?,
        stockMax: (j['stockMax'] as num?)?.toInt(),
        vatRate: (j['vatRate'] as num?)?.toDouble(),
        rxOnly: j['rxOnly'] == true,
      );

  final String description;
  final int quantity;
  final double unitPrice;

  /// Null for a line typed by hand.
  final String? productId;

  /// Null when the stock is not counted.
  final int? stockMax;

  /// The product's own VAT %; null means the business rate.
  final double? vatRate;
  final bool rxOnly;

  double get total => money2(unitPrice * quantity);

  CartLine withQuantity(int q) => CartLine(
        description: description,
        quantity: q,
        unitPrice: unitPrice,
        productId: productId,
        stockMax: stockMax,
        vatRate: vatRate,
        rxOnly: rxOnly,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'description': description,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'productId': productId,
        'stockMax': stockMax,
        'vatRate': vatRate,
        'rxOnly': rxOnly,
      };
}

/// What the invoice will say, so the cash asked for is the cash owed.
class Bill {
  const Bill(
      {required this.subtotal,
      required this.discount,
      required this.vatRate,
      required this.vat,
      this.vatMixed = false});

  /// VAT is charged after the discount. A product with its own VAT rate keeps
  /// it; the discount is then spread over the lines by value. Same steps as
  /// `order_checkout` in the database.
  factory Bill.of(Iterable<({double amount, double? vatRate})> lines,
      {required double businessVat, double discount = 0}) {
    final double usual = _rate(businessVat);
    final double subtotal = money2(lines.fold(0, (double a, l) => a + l.amount));
    final double off = money2(discount.clamp(0, subtotal).toDouble());
    final double net = money2(subtotal - off);
    final bool mixed = lines.any((l) => l.vatRate != null && _rate(l.vatRate!) != usual);
    final double vat;
    if (mixed) {
      final double weighted =
          lines.fold(0, (double a, l) => a + l.amount * (l.vatRate == null ? usual : _rate(l.vatRate!)));
      vat = subtotal > 0 ? money2(weighted / 100 * net / subtotal) : 0;
    } else {
      vat = money2(net * usual / 100);
    }
    return Bill(subtotal: subtotal, discount: off, vatRate: usual, vat: vat, vatMixed: mixed);
  }

  final double subtotal;
  final double discount;
  final double vatRate;
  final double vat;

  /// Products with different VAT rates: no single percentage to show.
  final bool vatMixed;

  double get total => money2(subtotal - discount + vat);
}

/// Goods coming back whose value pays for the new ones.
class ExchangeDraft {
  const ExchangeDraft(
      {required this.orderId,
      required this.invoiceNumber,
      required this.lines,
      required this.items,
      required this.credit,
      this.reason});
  final String orderId;
  final String invoiceNumber;
  final List<({String orderItemId, int quantity})> lines;

  /// "Shirt · M × 1", for the cashier to read.
  final List<String> items;
  final double credit;
  final String? reason;
}

typedef CartCustomer = ({String id, String name});

/// The sale being rung up.
class Cart {
  const Cart({
    this.lines = const <CartLine>[],
    this.customer,
    this.discountValue = 0,
    this.discountIsPercent = true,
    this.exchange,
    this.rxChecked = false,
  });

  final List<CartLine> lines;

  /// Null for a walk-in.
  final CartCustomer? customer;
  final double discountValue;
  final bool discountIsPercent;
  final ExchangeDraft? exchange;

  /// The cashier saw the prescription.
  final bool rxChecked;

  bool get isEmpty => lines.isEmpty;
  int get count => lines.fold(0, (int a, CartLine l) => a + l.quantity);
  List<String> get rxNames => <String>[
        for (final CartLine l in lines)
          if (l.rxOnly) l.description
      ];

  /// An exchange has no discount of its own.
  Bill bill(double businessVat) {
    final double sub = money2(lines.fold(0, (double a, CartLine l) => a + l.total));
    return Bill.of(
      lines.map((CartLine l) => (amount: l.total, vatRate: l.vatRate)),
      businessVat: businessVat,
      discount: exchange != null ? 0 : (discountIsPercent ? sub * _rate(discountValue) / 100 : discountValue),
    );
  }

  /// What the customer still pays after the exchange credit.
  double due(double businessVat) {
    final double left = bill(businessVat).total - (exchange?.credit ?? 0);
    return left <= 0 ? 0 : money2(left);
  }

  /// What goes back to the customer when the credit is more than the new goods.
  double giveBack(double businessVat) {
    final double over = (exchange?.credit ?? 0) - bill(businessVat).total;
    return over <= 0 ? 0 : money2(over);
  }

  /// The cart with one more of [line], or null when the stock has no more.
  Cart? add(CartLine line) {
    final int i = lines.indexWhere((CartLine l) => line.productId != null
        ? l.productId == line.productId
        : l.productId == null && l.description == line.description && l.unitPrice == line.unitPrice);
    final int now = i < 0 ? 0 : lines[i].quantity;
    final int? max = line.stockMax;
    if (max != null && now + line.quantity > max) return null;
    return copyWith(lines: <CartLine>[
      for (int j = 0; j < lines.length; j++) j == i ? line.withQuantity(now + line.quantity) : lines[j],
      if (i < 0) line,
    ]);
  }

  /// 0 removes the line. Never above the stock.
  Cart setQuantity(int index, int quantity) => copyWith(lines: <CartLine>[
        for (int j = 0; j < lines.length; j++)
          if (j != index)
            lines[j]
          else if (quantity > 0)
            lines[j].withQuantity(
                lines[j].stockMax == null || quantity <= lines[j].stockMax! ? quantity : lines[j].stockMax!),
      ]);

  Cart copyWith({List<CartLine>? lines, double? discountValue, bool? discountIsPercent, bool? rxChecked}) => Cart(
        lines: lines ?? this.lines,
        customer: customer,
        discountValue: discountValue ?? this.discountValue,
        discountIsPercent: discountIsPercent ?? this.discountIsPercent,
        exchange: exchange,
        rxChecked: rxChecked ?? this.rxChecked,
      );

  Cart withCustomer(CartCustomer? c) => Cart(
      lines: lines,
      customer: c,
      discountValue: discountValue,
      discountIsPercent: discountIsPercent,
      exchange: exchange,
      rxChecked: rxChecked);

  Cart withExchange(ExchangeDraft? e) => Cart(lines: lines, customer: customer, exchange: e, rxChecked: rxChecked);
}

/// Null while the cash does not cover [due].
double? changeFor(double due, double? cash) => cash == null || cash < due ? null : money2(cash - due);

/// A sale put aside to serve the next customer. Lives on this phone only.
class HeldSale {
  const HeldSale({required this.at, required this.cart});

  factory HeldSale.fromJson(Map<String, dynamic> j) => HeldSale(
        at: DateTime.parse(j['at'] as String),
        cart: Cart(
          lines: <CartLine>[
            for (final dynamic l in j['lines'] as List<dynamic>)
              CartLine.fromJson((l as Map<dynamic, dynamic>).cast<String, dynamic>()),
          ],
          customer: j['customerId'] == null
              ? null
              : (id: j['customerId'] as String, name: j['customerName'] as String? ?? ''),
          discountValue: (j['discount'] as num?)?.toDouble() ?? 0,
          discountIsPercent: j['percent'] != false,
        ),
      );

  final DateTime at;
  final Cart cart;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'at': at.toIso8601String(),
        'lines': <Map<String, dynamic>>[for (final CartLine l in cart.lines) l.toJson()],
        'customerId': cart.customer?.id,
        'customerName': cart.customer?.name,
        'discount': cart.discountValue,
        'percent': cart.discountIsPercent,
      };
}
