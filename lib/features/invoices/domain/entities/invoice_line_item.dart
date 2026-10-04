/// One line on an invoice being created or edited.
///
/// [productId] links the item to a saved product/service so the backend
/// can maintain its sales-rollup columns (`times_sold`, `total_revenue`, …).
/// [costPrice] (private) is used for gross-margin intelligence and is never
/// shown to the customer — it comes from the saved product record.
class InvoiceLineItem {
  const InvoiceLineItem({
    required this.description,
    this.descriptionAr,
    required this.quantity,
    required this.unitPrice,
    this.productId,
    this.costPrice,
  });

  final String description;
  final String? descriptionAr;
  final double quantity;
  final double unitPrice;

  /// Optional UUID — links this line to a saved product. The backend uses it
  /// to update the product's rollup columns after the invoice is created.
  final String? productId;

  /// Private cost/buying price for margin intelligence. Sent to the backend
  /// but never visible to the customer.
  final double? costPrice;

  double get lineTotal => quantity * unitPrice;
}
