import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/receipt_draft.dart';
import '../../domain/usecases/create_expense.dart';
import '../../domain/usecases/receipts.dart';
import 'create_expense_state.dart';

/// Records an expense in the business currency (the backend decides it), with
/// an optional receipt: scanned into a draft the owner reviews, then stored
/// privately once the expense is saved.
class CreateExpenseCubit extends Cubit<CreateExpenseState> {
  CreateExpenseCubit(this._createExpense, this._scanReceipt, this._attachReceipt) : super(const CreateExpenseState());
  final CreateExpense _createExpense;
  final ScanReceipt _scanReceipt;
  final AttachReceipt _attachReceipt;

  void setDescription(String v) => emit(state.copyWith(description: v));
  void setAmount(double v) => emit(state.copyWith(amount: v));
  void setSpentAt(DateTime v) => emit(state.copyWith(spentAt: v));
  void setCategory(String? v) => emit(state.copyWith(category: v));
  void removeReceipt() => emit(state.copyWith(clearReceipt: true, clearScanNotice: true));

  /// Keeps the file for upload and, for photos, asks the backend to read it.
  /// Returns the draft so the page can fill its text fields.
  Future<ReceiptDraft?> useReceipt(ReceiptFile file, {required bool arabic}) async {
    emit(state.copyWith(receipt: file, clearScanNotice: true));
    if (file.contentType == 'application/pdf') return null;
    emit(state.copyWith(scanning: true));
    final result = await _scanReceipt(file);
    if (isClosed) return null;
    return result.fold(
      (Failure f) {
        emit(state.copyWith(
          scanning: false,
          scanNotice: mapFailureToMessage(f,
              fallback: arabic ? 'تعذّرت قراءة الإيصال — أدخل البيانات يدويًا.' : "Couldn't read the receipt — fill it in yourself."),
        ));
        return null;
      },
      (ReceiptDraft d) {
        if (!d.isReceipt) {
          emit(state.copyWith(
              scanning: false,
              scanNotice: arabic ? 'لا تبدو هذه الصورة كإيصال. سيتم إرفاقها كما هي.' : "That doesn't look like a receipt. It will still be attached."));
          return null;
        }
        String? category = state.category;
        if (d.category != null) {
          final String lc = d.category!.toLowerCase();
          category = kExpenseCategories.firstWhere(
            (String c) => c.toLowerCase().contains(lc) || lc.contains(c.split(' ').first.toLowerCase()),
            orElse: () => state.category ?? 'Other',
          );
        }
        emit(state.copyWith(
          scanning: false,
          description: d.description ?? state.description,
          amount: d.amount ?? state.amount,
          spentAt: d.spentAt ?? state.spentAt,
          category: category,
          scanNotice: arabic ? 'قرأنا الإيصال — راجع البيانات قبل الحفظ.' : 'We read the receipt — check the details before saving.',
        ));
        return d;
      },
    );
  }

  Future<void> submit({required bool arabic}) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(submission: const FormSubmitting()));
    final result = await _createExpense(CreateExpenseParams(
      description: state.description.trim(),
      amount: state.amount,
      spentAt: state.spentAt ?? DateTime.now(),
      category: state.category,
    ));
    if (isClosed) return;
    await result.fold(
      (Failure f) async => emit(state.copyWith(
            submission: FormFailure(mapFailureToMessage(f, fallback: arabic ? 'لم يُحفظ المصروف.' : 'Could not save expense.')),
          )),
      (Expense saved) async {
        final ReceiptFile? receipt = state.receipt;
        String? warning;
        if (receipt != null) {
          final attached = await _attachReceipt(AttachReceiptParams(expenseId: saved.id, file: receipt));
          warning = attached.fold(
            (Failure f) => mapFailureToMessage(f,
                fallback: arabic
                    ? 'حُفظ المصروف، لكن لم يُرفع الإيصال. يمكنك إرفاقه لاحقًا.'
                    : "The expense was saved, but the receipt didn't upload. You can attach it later."),
            (_) => null,
          );
        }
        if (!isClosed) emit(state.copyWith(receiptWarning: warning, submission: const FormSuccess()));
      },
    );
  }
}
