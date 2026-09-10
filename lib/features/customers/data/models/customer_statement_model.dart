import '../../../invoices/data/models/invoice_list_item_model.dart';
import '../../domain/entities/customer_statement.dart';
import 'customer_model.dart';

class CustomerStatementModel extends CustomerStatement {
  const CustomerStatementModel({
    required super.customer,
    required super.totals,
    required super.invoices,
  });

  factory CustomerStatementModel.fromJson(Map<String, dynamic> json) {
    final customerJson = json['customer'] as Map<String, dynamic>;
    final totalsJson = json['totals'] as Map<String, dynamic>;
    final invoicesJson = json['invoices'] as List<dynamic>? ?? [];

    return CustomerStatementModel(
      customer: CustomerModel.fromJson(customerJson),
      totals: CustomerTotals(
        invoiced: (totalsJson['invoiced'] as num? ?? 0).toDouble(),
        collected: (totalsJson['collected'] as num? ?? 0).toDouble(),
        outstanding: (totalsJson['outstanding'] as num? ?? 0).toDouble(),
        invoiceCount: (totalsJson['invoice_count'] as num? ?? 0).toInt(),
      ),
      invoices: invoicesJson
          .map((e) => InvoiceListItemModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
