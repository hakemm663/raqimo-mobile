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
        nameAr: json['name_ar'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        company: json['company'] as String?,
        address: json['address'] as String?,
        taxNumber: json['tax_number'] as String?,
        currency: json['currency'] as String? ?? 'EGP',
        notes: json['notes'] as String?,
        totalInvoiced: (json['total_invoiced'] as num? ?? 0).toDouble(),
        outstanding: (json['outstanding_balance'] as num? ?? 0).toDouble(),
        overdueInvoices: (json['overdue_invoices'] as num? ?? 0).toInt(),
      );
}
