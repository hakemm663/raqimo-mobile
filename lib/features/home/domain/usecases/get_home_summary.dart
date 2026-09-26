import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../../../invoices/domain/entities/invoice_list_item.dart';
import '../../../invoices/domain/entities/invoice_status.dart';
import '../../../invoices/domain/repositories/invoice_repository.dart';
import '../entities/home_change.dart';
import '../entities/home_summary.dart';
import '../repositories/home_repository.dart';

/// Builds the Home KPIs the way the WEBSITE does (raqimo-web AppContext
/// "Derived metrics"): amounts are aggregated from the invoice + expense
/// lists so mobile == web exactly; the change %s come from the backend
/// home-dashboard report (rolling 30d vs prior 30d, same as the web).
///
/// Degrades gracefully: if the change report fails but the lists load, the
/// summary is still returned with null change %s (chips hidden). The summary
/// only fails if the invoice or expense lists can't be loaded.
class GetHomeSummary implements UseCase<HomeSummary, NoParams> {
  const GetHomeSummary(
    this._invoiceRepository,
    this._expenseRepository,
    this._homeRepository,
  );

  final InvoiceRepository _invoiceRepository;
  final ExpenseRepository _expenseRepository;
  final HomeRepository _homeRepository;

  /// Web parity: raqimo-web computes its dashboard totals from
  /// `listInvoices({limit:100})` / `listExpenses({limit:100})`. We request the
  /// SAME 100 (backend returns the most recent by issue_date desc) so the
  /// numbers match the website exactly today. If the web later drops this cap,
  /// revisit here.
  static const int webParityLimit = 100;

  @override
  Future<Either<Failure, HomeSummary>> call(NoParams params) async {
    final results = await Future.wait(<Future<dynamic>>[
      _invoiceRepository.getInvoices(limit: webParityLimit),
      _expenseRepository.getExpenses(limit: webParityLimit),
      _homeRepository.getChange(),
    ]);

    final invoicesResult = results[0] as Either<Failure, List<InvoiceListItem>>;
    final expensesResult = results[1] as Either<Failure, List<Expense>>;
    final changeResult = results[2] as Either<Failure, HomeChange>;

    // The change report is optional — never let it fail the whole summary.
    final HomeChange change =
        changeResult.getOrElse((_) => HomeChange.empty);

    return invoicesResult.flatMap(
      (List<InvoiceListItem> invoices) => expensesResult.map(
        (List<Expense> expenses) => _compute(invoices, expenses, change),
      ),
    );
  }

  /// Pure, testable aggregation — mirrors AppContext.tsx exactly.
  static HomeSummary _compute(
    List<InvoiceListItem> invoices,
    List<Expense> expenses,
    HomeChange change,
  ) {
    double revenue = 0;
    double collected = 0;
    double outstanding = 0;
    int outstandingCount = 0;

    for (final InvoiceListItem inv in invoices) {
      // The web hides voided invoices from every list at load time, so they
      // contribute to nothing.
      if (inv.status == InvoiceStatus.voided) continue;

      // totalRevenue = Σ every non-void invoice's total (incl. draft).
      revenue += inv.total;

      switch (inv.status) {
        // totalCollected = Σ PAID invoices' full total (web's definition).
        case InvoiceStatus.paid:
          collected += inv.total;
        // totalOutstanding = Σ outstanding/overdue invoices' total. The web
        // maps sent/partial/cancelled/unknown → "outstanding".
        case InvoiceStatus.sent:
        case InvoiceStatus.partial:
        case InvoiceStatus.overdue:
        case InvoiceStatus.cancelled:
          outstanding += inv.total;
          outstandingCount++;
        // Drafts count toward revenue only (web maps draft → "draft").
        case InvoiceStatus.draft:
          break;
        case InvoiceStatus.voided:
          break;
      }
    }

    final double expensesTotal =
        expenses.fold<double>(0, (double a, Expense e) => a + e.amount);
    final double netProfit = collected - expensesTotal;
    // round(collected/revenue*100); ≤100 by construction. Clamp defensively.
    final double collectionRate =
        revenue > 0 ? (collected / revenue * 100).roundToDouble().clamp(0, 100) : 0;

    return HomeSummary(
      netProfit: netProfit,
      revenue: revenue,
      collected: collected,
      expenses: expensesTotal,
      outstanding: outstanding,
      outstandingInvoiceCount: outstandingCount,
      collectionRate: collectionRate,
      netProfitChangePct: change.netProfitPct ?? 0,
      revenueChangePct: change.revenuePct,
      collectedChangePct: change.collectedPct,
      expensesChangePct: change.expensesPct,
      currencyCode: change.currencyCode,
    );
  }
}
