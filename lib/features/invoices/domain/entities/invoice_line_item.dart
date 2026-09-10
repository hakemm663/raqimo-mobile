class InvoiceLineItem {
  final String description;
  final double quantity;
  final double unitPrice;

  const InvoiceLineItem({required this.description, required this.quantity, required this.unitPrice});

  double get lineTotal => quantity * unitPrice;
}
