import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/receipt_draft.dart';
import '../../domain/usecases/create_expense.dart';
import '../../domain/usecases/receipts.dart';
import '../../domain/usecases/update_expense.dart';
import 'create_expense_state.dart';

/// Records an expense in the business currency (the backend decides it), with
/// an optional receipt: read into a draft the person checks, then stored
/// privately once the expense is saved.
class CreateExpenseCubit extends Cubit<CreateExpenseState> {
  CreateExpenseCubit(this._createExpense, this._scanReceipt, this._attachReceipt, this._updateExpense)
      : super(const CreateExpenseState());
  final CreateExpense _createExpense;
  final ScanReceipt _scanReceipt;
  final AttachReceipt _attachReceipt;
  final UpdateExpense _updateExpense;

  /// The expense being changed. Null for a new one.
  Expense? _editing;

  void edit(Expense e) {
    _editing = e;
    emit(CreateExpenseState(description: e.description, amount: e.amount, spentAt: e.spentAt, category: e.category));
  }

  void setDescription(String v) => emit(state.copyWith(description: v));
  void setAmount(double v) => emit(state.copyWith(amount: v));
  void setSpentAt(DateTime v) => emit(state.copyWith(spentAt: v));
  void setCategory(String v) => emit(state.copyWith(category: v));
  void removeReceipt() => emit(state.copyWith(clearReceipt: true, reading: ReceiptReading.none));

  /// Keeps the photo and asks the server to read it. Returns what was read, so
  /// the page can fill its text fields.
  Future<ReceiptDraft?> useReceipt(ReceiptFile file) async {
    emit(state.copyWith(receipt: file, reading: ReceiptReading.busy));
    final Either<Failure, ReceiptDraft> result = await _scanReceipt(file);
    // Removed or replaced while it was being read.
    if (isClosed || !identical(state.receipt, file)) return null;
    final ReceiptDraft? d = result.toNullable();
    final bool empty = d != null && d.amount == null && d.description == null && d.spentAt == null;
    if (d == null || !d.isReceipt || empty) {
      emit(state.copyWith(reading: d == null || d.isReceipt ? ReceiptReading.unreadable : ReceiptReading.notReceipt));
      return null;
    }
    emit(state.copyWith(
      reading: ReceiptReading.read,
      description: d.description,
      amount: d.amount,
      spentAt: d.spentAt,
      category: _category(d.category),
    ));
    return d;
  }

  /// One of the usual names, or the word that was read ("Food").
  static String? _category(String? read) {
    final String word = read?.trim().toLowerCase() ?? '';
    if (word.isEmpty) return null;
    return kExpenseCategories.firstWhere((String c) => c.toLowerCase() == word, orElse: () => read!.trim());
  }

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(saving: true));
    final String description = state.description.trim();
    final Either<Failure, Expense> result = switch (_editing) {
      final Expense e => await _updateExpense(UpdateExpenseParams(
          id: e.id, description: description, amount: state.amount, spentAt: state.spentAt, category: state.category)),
      null => await _createExpense(CreateExpenseParams(
          description: description,
          amount: state.amount,
          spentAt: state.spentAt ?? DateTime.now(),
          category: state.category)),
    };
    if (isClosed) return;
    final Expense? saved = result.toNullable();
    if (saved == null) {
      emit(state.copyWith(saving: false, failure: result.getLeft().toNullable()));
      return;
    }
    bool attached = true;
    if (state.receipt case final ReceiptFile file) {
      final Either<Failure, Unit> r = await _attachReceipt(AttachReceiptParams(expenseId: saved.id, file: file));
      attached = r.isRight();
    }
    if (!isClosed) emit(state.copyWith(saving: false, savedWithReceipt: attached));
  }
}
