import 'package:fpdart/fpdart.dart' show Either;

import '../../../core/error/failures.dart';
import 'accounts.dart';

typedef SavedAccounts = ({Books books, Statements statements, DateTime at});

abstract interface class AccountsRepository {
  Future<Either<Failure, Books>> getBooks();
  Future<Either<Failure, Books>> start();
  Future<Either<Failure, Statements>> getStatements(Books books, Span span);

  /// What was read last on this phone, or null.
  Future<SavedAccounts?> getSaved();
  Future<Either<Failure, List<Account>>> getAccounts();
  Future<Either<Failure, Page<LedgerRow>>> getLedger(String code, Span span, {required int offset});
  Future<Either<Failure, Page<Entry>>> getJournal(Span span, {required int offset, required int limit});
  Future<Either<Failure, Checks>> getChecks(DateTime to);
  Future<Either<Failure, Books>> close(DateTime month);
  Future<Either<Failure, Books>> reopen(DateTime month, String reason);

  /// The invoice a payment belongs to; null when there is none any more.
  Future<Either<Failure, String?>> invoiceOfPayment(String paymentId, DateTime day);
  Future<Either<Failure, ExpenseDocument?>> getExpense(String id, DateTime day);
}
