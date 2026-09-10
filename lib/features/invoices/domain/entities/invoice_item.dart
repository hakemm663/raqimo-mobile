class InvoiceItem {
  final String id;
  final String description;
  final String? descriptionAr;
  final double quantity;
  final double unitPrice;
  final double lineTotal;
  final int position;

  const InvoiceItem({
    required this.id,
    required this.description,
    this.descriptionAr,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.position,
  });
}
