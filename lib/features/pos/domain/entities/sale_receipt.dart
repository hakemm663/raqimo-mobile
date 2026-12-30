/// The printed receipt, with the numbers the invoice was billed with.
class SaleReceipt {
  const SaleReceipt({
    required this.total,
    required this.currency,
    required this.issuedAt,
    required this.items,
    this.shopName,
    this.shopNameAr,
    this.shopAddress,
    this.shopPhone,
    this.taxNumber,
    this.orderNumber,
    this.invoiceNumber,
    this.invoiceId,
    this.subtotal = 0,
    this.discount = 0,
    this.vatRate = 0,
    this.vatMixed = false,
    this.vat = 0,
    this.payments = const <({String method, double amount})>[],
  });

  final String? shopName;
  final String? shopNameAr;
  final String? shopAddress;
  final String? shopPhone;
  final String? taxNumber;
  final String? orderNumber;

  /// Null while the order has no invoice, so nothing was paid.
  final String? invoiceNumber;
  final String? invoiceId;
  final DateTime issuedAt;
  final String currency;
  final double subtotal;
  final double discount;
  final double vatRate;
  final bool vatMixed;
  final double vat;
  final double total;
  final List<({String method, double amount})> payments;
  final List<({String name, double quantity, double total})> items;
}
