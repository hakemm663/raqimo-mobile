import '../../../../core/presentation/form_submission_state.dart';
import '../../../customers/domain/entities/customer.dart';
import '../../domain/entities/invoice_line_item.dart';

const List<String> supportedCurrencies = <String>['EGP', 'SAR', 'USD'];
/// Default optional tax rate applied when the user turns on the invoice tax
/// line. Neutral, user-controlled — not a compliance/authority claim.
const double defaultTaxRate = 0.14;

class CreateInvoiceState {
  final Customer? customer;
  final String currencyCode;
  final List<InvoiceLineItem> items;
  final double discount;
  final bool applyVat;
  final String? notes;
  final DateTime? dueAt;
  final FormSubmissionState submission;

  const CreateInvoiceState({
    this.customer,
    this.currencyCode = 'EGP',
    this.items = const <InvoiceLineItem>[],
    this.discount = 0,
    this.applyVat = true,
    this.notes,
    this.dueAt,
    this.submission = const FormIdle(),
  });

  double get subtotal => items.fold(0, (double sum, InvoiceLineItem i) => sum + i.lineTotal);
  double get tax => applyVat ? subtotal * defaultTaxRate : 0;
  double get total => subtotal - discount + tax;

  bool get canSubmit => items.isNotEmpty && submission is! FormSubmitting;

  CreateInvoiceState copyWith({
    Customer? customer,
    String? currencyCode,
    List<InvoiceLineItem>? items,
    double? discount,
    bool? applyVat,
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
      notes: notes ?? this.notes,
      dueAt: dueAt ?? this.dueAt,
      submission: submission ?? this.submission,
    );
  }
}
