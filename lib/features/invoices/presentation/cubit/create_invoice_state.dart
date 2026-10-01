import '../../../../core/presentation/form_submission_state.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../domain/entities/invoice_line_item.dart';

const List<String> supportedCurrencies = <String>['EGP', 'SAR', 'AED', 'USD', 'EUR'];

class CreateInvoiceState {
  final Customer? customer;
  final String currencyCode;
  final List<InvoiceLineItem> items;
  final double discount;
  final bool applyVat;

  /// VAT % used when [applyVat] is on — the business's own default rate.
  final double vatRate;
  final String? notes;
  final DateTime? dueAt;
  final FormSubmissionState submission;

  const CreateInvoiceState({
    this.customer,
    this.currencyCode = 'EGP',
    this.items = const <InvoiceLineItem>[],
    this.discount = 0,
    this.applyVat = false,
    this.vatRate = 0,
    this.notes,
    this.dueAt,
    this.submission = const FormIdle(),
  });

  double get subtotal => _round(items.fold(0, (double sum, InvoiceLineItem i) => sum + _round(i.lineTotal)));

  /// Same formula as the database (recalc_invoice): VAT on the discounted
  /// amount, each step rounded to 2 decimals — so the preview equals the
  /// saved invoice.
  double get _base => (subtotal - discount) < 0 ? 0 : subtotal - discount;
  double get tax => applyVat ? _round(_base * vatRate / 100) : 0;
  double get total => _round(_base + tax);

  static double _round(double v) => (v * 100).roundToDouble() / 100;

  bool get canSubmit => items.isNotEmpty && submission is! FormSubmitting;

  CreateInvoiceState copyWith({
    Customer? customer,
    String? currencyCode,
    List<InvoiceLineItem>? items,
    double? discount,
    bool? applyVat,
    double? vatRate,
    String? notes,
    DateTime? dueAt,
    FormSubmissionState? submission,
  }) {
    return CreateInvoiceState(
      customer: customer ?? this.customer,
      currencyCode: currencyCode ?? this.currencyCode,
      items: items ?? this.items,
      discount: discount ?? this.discount,
      applyVat: applyVat ?? this.applyVat,
      vatRate: vatRate ?? this.vatRate,
      notes: notes ?? this.notes,
      dueAt: dueAt ?? this.dueAt,
      submission: submission ?? this.submission,
    );
  }
}
