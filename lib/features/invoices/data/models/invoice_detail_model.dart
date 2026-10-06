import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_customer.dart';
import '../../domain/entities/invoice_item.dart';
import '../../domain/entities/invoice_status.dart';

class InvoiceDetailModel extends Invoice {
  const InvoiceDetailModel({
    required super.id,
    required super.invoiceNumber,
    required super.status,
    required super.currency,
    required super.issueDate,
    super.dueDate,
    required super.subtotal,
    required super.discountAmount,
    required super.vatRate,
    required super.vatAmount,
    required super.total,
    required super.amountPaid,
    super.notes,
    super.publicShareToken,
    required super.createdAt,
    required super.updatedAt,
    super.customer,
    required super.items,
    super.canVoid,
    super.canRecordPayment,
  });

  factory InvoiceDetailModel.fromJson(Map<String, dynamic> json) {
    final customerJson = json['customer'] as Map<String, dynamic>?;
    final itemsJson = json['items'] as List<dynamic>? ?? [];

    return InvoiceDetailModel(
      id: json['id'] as String? ?? '',
      invoiceNumber: json['invoice_number'] as String? ?? '',
      status: InvoiceStatus.fromDb(json['status'] as String? ?? 'draft'),
      currency: json['currency'] as String? ?? 'EGP',
      issueDate: DateTime.parse(
          json['issue_date'] as String? ?? DateTime.now().toIso8601String()),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      subtotal: (json['subtotal'] as num? ?? 0).toDouble(),
      discountAmount: (json['discount_amount'] as num? ?? 0).toDouble(),
      vatRate: (json['vat_rate'] as num? ?? 0).toDouble(),
      vatAmount: (json['vat_amount'] as num? ?? 0).toDouble(),
      total: (json['total'] as num? ?? 0).toDouble(),
      amountPaid: (json['amount_paid'] as num? ?? 0).toDouble(),
      notes: json['notes'] as String?,
      publicShareToken: json['public_share_token'] as String?,
      createdAt: DateTime.parse(
          json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updated_at'] as String? ?? DateTime.now().toIso8601String()),
      customer: customerJson == null ? null : _parseCustomer(customerJson),
      items: itemsJson
          .map((e) => _parseItem(e as Map<String, dynamic>))
          .toList(growable: false),
      canVoid: json['can_void'] as bool? ?? false,
      canRecordPayment: json['can_record_payment'] as bool? ?? false,
    );
  }

  static InvoiceCustomer _parseCustomer(Map<String, dynamic> json) =>
      InvoiceCustomer(
        id: json['id'] as String? ?? '',
        code: json['code'] as String?,
        name: json['name'] as String? ?? '',
        nameAr: json['name_ar'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        company: json['company'] as String?,
      );

  static InvoiceItem _parseItem(Map<String, dynamic> json) => InvoiceItem(
        id: json['id'] as String? ?? '',
        description: json['description'] as String? ?? '',
        descriptionAr: json['description_ar'] as String?,
        quantity: (json['quantity'] as num? ?? 0).toDouble(),
        unitPrice: (json['unit_price'] as num? ?? 0).toDouble(),
        lineTotal: (json['line_total'] as num? ?? 0).toDouble(),
        position: (json['position'] as num? ?? 0).toInt(),
      );
}
