import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/receipt_draft.dart';
import '../repositories/expense_repository.dart';

class ReceiptFile {
  const ReceiptFile({required this.bytes, required this.contentType});
  final List<int> bytes;

  /// image/jpeg | image/png | image/webp | image/heic | application/pdf
  final String contentType;
}

class ScanReceipt implements UseCase<ReceiptDraft, ReceiptFile> {
  const ScanReceipt(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, ReceiptDraft>> call(ReceiptFile f) => _repository.scanReceipt(f.bytes, f.contentType);
}

class AttachReceiptParams {
  const AttachReceiptParams({required this.expenseId, required this.file});
  final String expenseId;
  final ReceiptFile file;
}

class AttachReceipt implements UseCase<Unit, AttachReceiptParams> {
  const AttachReceipt(this._repository);
  final ExpenseRepository _repository;

  static const int maxBytes = 8 * 1024 * 1024;

  @override
  Future<Either<Failure, Unit>> call(AttachReceiptParams p) async {
    if (p.file.bytes.length > maxBytes) {
      return left(const ValidationFailure('receipt', debugMessage: 'Receipts must be 8 MB or smaller.'));
    }
    return _repository.attachReceipt(p.expenseId, p.file.bytes, p.file.contentType);
  }
}

class GetReceiptUrl implements UseCase<String, String> {
  const GetReceiptUrl(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, String>> call(String expenseId) => _repository.receiptUrl(expenseId);
}
