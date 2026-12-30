import '../../domain/entities/invoice_list_item.dart';
import '../../domain/entities/invoice_status.dart';

class InvoiceListItemModel extends InvoiceListItem {
  const InvoiceListItemModel({
    required super.id,
    required super.invoiceNumber,
    required super.customerName,
    required super.total,
    required super.amountPaid,
    required super.currencyCode,
    required super.status,
    required super.issuedAt,
    required super.dueAt,
    super.paidAt,
    super.lastEvent,
  });

  factory InvoiceListItemModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>?;
    final String? paidAtRaw = json['paid_at'] as String?;
    return InvoiceListItemModel(
      id: json['id'] as String,
      invoiceNumber: json['invoice_number'] as String,
      customerName: customer?['name'] as String?,
      total: (json['total'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num? ?? 0).toDouble(),
      currencyCode: (json['currency'] as String?) ?? (json['currency_code'] as String? ?? 'EGP'),
      status: InvoiceStatus.fromDb(json['status'] as String),
      issuedAt: DateTime.parse((json['issue_date'] as String?) ?? (json['issued_at'] as String)),
      dueAt: json['due_date'] == null && json['due_at'] == null
          ? null
          : DateTime.parse((json['due_date'] as String?) ?? (json['due_at'] as String)),
      lastEvent: switch (json['last_event']) {
        {'type': final String type, 'at': final String at} => (type: type, at: DateTime.parse(at).toLocal()),
        _ => null,
      },
      paidAt: paidAtRaw != null ? DateTime.tryParse(paidAtRaw)?.toLocal() : null,
    );
  }
}
