import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/usecases/create_expense.dart';
import 'create_expense_state.dart';

class CreateExpenseCubit extends Cubit<CreateExpenseState> {
  CreateExpenseCubit(this._createExpense) : super(const CreateExpenseState());
  final CreateExpense _createExpense;

  void setDescription(String v) => emit(state.copyWith(description: v));
  void setAmount(double v) => emit(state.copyWith(amount: v));
  void setCurrency(String v) => emit(state.copyWith(currencyCode: v));
  void setDate(DateTime v) => emit(state.copyWith(date: v));
  void setCategory(String? v) => emit(state.copyWith(category: v));
  void setNotes(String? v) => emit(state.copyWith(notes: v));

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(submission: const FormSubmitting()));
    final result = await _createExpense(CreateExpenseParams(
      description: state.description.trim(),
      amount: state.amount,
      currencyCode: state.currencyCode,
      date: state.date ?? DateTime.now(),
      category: state.category,
      notes: state.notes?.trim(),
    ));
    result.fold(
      (Failure f) => emit(state.copyWith(
        submission: FormFailure(mapFailureToMessage(f, fallback: 'Could not save expense.')),
      )),
      (_) => emit(state.copyWith(submission: const FormSuccess())),
    );
  }
}
