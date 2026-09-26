import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/features/expenses/domain/entities/expense.dart';
import 'package:raqimo/features/expenses/domain/repositories/expense_repository.dart';
import 'package:raqimo/features/home/domain/entities/home_change.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';
import 'package:raqimo/features/home/domain/repositories/home_repository.dart';
import 'package:raqimo/features/home/domain/usecases/get_home_summary.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_list_item.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_status.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_repository.dart';

InvoiceListItem _inv(double total, InvoiceStatus status) => InvoiceListItem(
      id: 't',
      invoiceNumber: 'INV',
      customerName: 'C',
      total: total,
      amountPaid: 0,
      currencyCode: 'EGP',
      status: status,
      issuedAt: DateTime(2026, 1, 1),
      dueAt: null,
    );

Expense _exp(double amount) => Expense(
      id: 'e',
      description: 'x',
      amount: amount,
      currency: 'EGP',
      spentAt: DateTime(2026, 1, 1),
    );

class _FakeInvoiceRepo implements InvoiceRepository {
  _FakeInvoiceRepo(this.result);
  final Either<Failure, List<InvoiceListItem>> result;
  int? lastLimit;
  @override
  Future<Either<Failure, List<InvoiceListItem>>> getInvoices({
    String? status,
    int? limit,
  }) async {
    lastLimit = limit;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeExpenseRepo implements ExpenseRepository {
  _FakeExpenseRepo(this.result);
  final Either<Failure, List<Expense>> result;
  int? lastLimit;
  @override
  Future<Either<Failure, List<Expense>>> getExpenses({
    String? category,
    int? limit,
  }) async {
    lastLimit = limit;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeHomeRepo implements HomeRepository {
  _FakeHomeRepo(this.result);
  final Either<Failure, HomeChange> result;
  @override
  Future<Either<Failure, HomeChange>> getChange() async => result;
}

Future<HomeSummary> _run({
  required List<InvoiceListItem> invoices,
  required List<Expense> expenses,
  Either<Failure, HomeChange>? change,
}) async {
  final GetHomeSummary usecase = GetHomeSummary(
    _FakeInvoiceRepo(right(invoices)),
    _FakeExpenseRepo(right(expenses)),
    _FakeHomeRepo(change ?? right(const HomeChange())),
  );
  final result = await usecase(const NoParams());
  return result.getOrElse((_) => throw StateError('expected right'));
}

void main() {
  group('GetHomeSummary — web-identical aggregation', () {
    test('net profit = Σ paid-invoice totals − Σ expenses (cash basis)',
        () async {
      final HomeSummary s = await _run(
        invoices: <InvoiceListItem>[
          _inv(10000, InvoiceStatus.paid),
          _inv(5000, InvoiceStatus.paid),
          _inv(3000, InvoiceStatus.sent), // outstanding, not collected
        ],
        expenses: <Expense>[_exp(4000), _exp(1000)],
      );

      expect(s.collected, 15000); // 10000 + 5000 paid totals
      expect(s.expenses, 5000);
      expect(s.netProfit, 10000); // 15000 − 5000
    });

    test('revenue = Σ all non-void invoice totals (incl. draft)', () async {
      final HomeSummary s = await _run(
        invoices: <InvoiceListItem>[
          _inv(1000, InvoiceStatus.paid),
          _inv(2000, InvoiceStatus.draft),
          _inv(4000, InvoiceStatus.overdue),
          _inv(9999, InvoiceStatus.voided), // excluded entirely
        ],
        expenses: <Expense>[],
      );

      expect(s.revenue, 7000); // 1000 + 2000 + 4000, void excluded
    });

    test('outstanding = Σ sent/partial/overdue/cancelled totals + count',
        () async {
      final HomeSummary s = await _run(
        invoices: <InvoiceListItem>[
          _inv(1000, InvoiceStatus.sent),
          _inv(2000, InvoiceStatus.partial),
          _inv(3000, InvoiceStatus.overdue),
          _inv(500, InvoiceStatus.draft), // not outstanding
          _inv(7000, InvoiceStatus.paid), // not outstanding
        ],
        expenses: <Expense>[],
      );

      expect(s.outstanding, 6000);
      expect(s.outstandingInvoiceCount, 3);
    });

    test('collection rate is capped ≤100 and never reads >100%', () async {
      // 8000 paid of 10000 invoiced => 80%.
      final HomeSummary s = await _run(
        invoices: <InvoiceListItem>[
          _inv(8000, InvoiceStatus.paid),
          _inv(2000, InvoiceStatus.sent),
        ],
        expenses: <Expense>[],
      );
      expect(s.collectionRate, 80);
      expect(s.collectionRate <= 100, isTrue);
    });

    test('collection rate is 0 when nothing invoiced', () async {
      final HomeSummary s = await _run(invoices: <InvoiceListItem>[], expenses: <Expense>[]);
      expect(s.collectionRate, 0);
    });
  });

  test('web parity: fetches invoices AND expenses capped at 100', () async {
    final _FakeInvoiceRepo invoices =
        _FakeInvoiceRepo(right(<InvoiceListItem>[]));
    final _FakeExpenseRepo expenses = _FakeExpenseRepo(right(<Expense>[]));
    final GetHomeSummary usecase = GetHomeSummary(
      invoices,
      expenses,
      _FakeHomeRepo(right(const HomeChange())),
    );

    await usecase(const NoParams());

    expect(invoices.lastLimit, 100);
    expect(expenses.lastLimit, 100);
    expect(GetHomeSummary.webParityLimit, 100);
  });

  group('GetHomeSummary — change %s', () {
    test('maps present change %s (incl. negative) from the report', () async {
      final HomeSummary s = await _run(
        invoices: <InvoiceListItem>[_inv(1000, InvoiceStatus.paid)],
        expenses: <Expense>[],
        change: right(const HomeChange(
          revenuePct: 5.1,
          collectedPct: 2.0,
          expensesPct: -1.2,
          currencyCode: 'EGP',
        )),
      );
      expect(s.revenueChangePct, 5.1);
      expect(s.collectedChangePct, 2.0);
      expect(s.expensesChangePct, -1.2);
    });

    test('leaves change %s null (chip hidden) when the report fails', () async {
      final HomeSummary s = await _run(
        invoices: <InvoiceListItem>[_inv(1000, InvoiceStatus.paid)],
        expenses: <Expense>[],
        change: left(const ServerFailure()),
      );
      // Amounts still computed; change %s null so the UI hides the chips.
      expect(s.collected, 1000);
      expect(s.revenueChangePct, isNull);
      expect(s.collectedChangePct, isNull);
      expect(s.expensesChangePct, isNull);
    });
  });
}
