import '../../domain/entities/customer.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    required super.id,
    super.code,
    required super.name,
    super.nameAr,
    super.phone,
    super.email,
    super.company,
    super.address,
    super.taxNumber,
    super.currency,
    super.notes,
    super.totalInvoiced,
    super.outstanding,
    super.overdueInvoices,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => CustomerModel(
        id: json['id'] as String,
        code: json['code'] as String?,
        name: json['name'] as String,
        nameAr: _text(json['name_ar']),
        phone: _text(json['phone']),
        email: _text(json['email']),
        company: _text(json['company']),
        address: _text(json['address']),
        taxNumber: _text(json['tax_number']),
        currency: json['currency'] as String? ?? 'EGP',
        notes: _text(json['notes']),
        totalInvoiced: (json['total_invoiced'] as num? ?? 0).toDouble(),
        outstanding: (json['outstanding_balance'] as num? ?? 0).toDouble(),
        overdueInvoices: (json['overdue_invoices'] as num? ?? 0).toInt(),
      );

  /// A field that someone emptied comes back as ''.
  static String? _text(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
}
