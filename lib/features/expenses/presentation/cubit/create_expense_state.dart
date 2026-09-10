import '../../../../core/presentation/form_submission_state.dart';

class CreateExpenseState {
  const CreateExpenseState({
    this.description = '',
    this.amount = 0.0,
    this.currencyCode = 'EGP',
    this.date,
    this.category,
    this.notes,
    this.submission = const FormIdle(),
  });

  final String description;
  final double amount;
  final String currencyCode;
  final DateTime? date;
  final String? category;
  final String? notes;
  final FormSubmissionState submission;

  bool get canSubmit =>
      description.trim().isNotEmpty && amount > 0 && submission is! FormSubmitting;

  CreateExpenseState copyWith({
    String? description,
    double? amount,
    String? currencyCode,
    DateTime? date,
    String? category,
    String? notes,
    FormSubmissionState? submission,
  }) =>
      CreateExpenseState(
        description: description ?? this.description,
        amount: amount ?? this.amount,
        currencyCode: currencyCode ?? this.currencyCode,
        date: date ?? this.date,
        category: category ?? this.category,
        notes: notes ?? this.notes,
        submission: submission ?? this.submission,
      );
}
