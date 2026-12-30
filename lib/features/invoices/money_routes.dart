import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/ui.dart';
import '../../core/di/injection.dart';
import '../../core/error/failure_text.dart';
import '../../core/error/failures.dart';
import '../../core/router/page_transition.dart';
import '../../core/share/shared_inbox.dart';
import '../../l10n/app_localizations.dart';
import '../customers/domain/entities/customer.dart';
import '../customers/presentation/pages/create_customer_page.dart';
import '../customers/presentation/pages/customers_list_page.dart';
import '../expenses/presentation/pages/budgets_page.dart';
import '../expenses/presentation/pages/create_expense_page.dart';
import '../expenses/presentation/pages/expenses_page.dart';
import '../products/domain/entities/product.dart';
import '../products/domain/usecases/product_usecases.dart';
import '../products/presentation/cubit/products_cubit.dart';
import '../products/presentation/pages/products_page.dart';
import 'domain/entities/invoice_line_item.dart';
import 'presentation/pages/create_invoice_page.dart';
import 'presentation/pages/invoice_schedule_page.dart';
import 'presentation/pages/invoice_schedules_page.dart';
import 'presentation/pages/payment_reminders_page.dart';
import 'presentation/pages/sales_page.dart';

/// Full-screen routes of the Money features. They open above the tab bar, and
/// the router's sign-in and business checks already cover them.
final List<RouteBase> moneyRoutes = <RouteBase>[
  _page('/invoices', const InvoicesPage()),
  GoRoute(
    path: '/invoices/new',
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
      context: context,
      state: state,
      // Opened from a customer or a product, the form starts with it.
      child: CreateInvoicePage(
        prefilledCustomer: state.extra is Customer ? state.extra! as Customer : null,
        initialItem: state.extra is InvoiceLineItem ? state.extra! as InvoiceLineItem : null,
      ),
    ),
  ),
  _page('/customers', const CustomersListPage()),
  _page('/customers/new', const CreateCustomerPage()),
  _page('/products', const ProductsPage()),
  GoRoute(
    path: '/products/:id',
    pageBuilder: (BuildContext context, GoRouterState state) {
      final String id = state.pathParameters['id']!;
      return fadeSlidePage(
        context: context,
        state: state,
        child: _ProductDetailRoute(productId: id),
      );
    },
  ),
  _page('/expenses', const ExpensesPage()),
  GoRoute(
    path: '/expenses/new',
    pageBuilder: (BuildContext context, GoRouterState state) => fadeSlidePage(
      context: context,
      state: state,
      child: CreateExpensePage(shared: state.extra is SharedFile ? state.extra! as SharedFile : null),
    ),
  ),
  _page('/budgets', const BudgetsPage()),
  _page('/payment-reminders', const PaymentRemindersPage()),
  _page('/recurring-invoices', const InvoiceSchedulesPage()),
  GoRoute(
    path: '/recurring-invoices/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: InvoiceSchedulePage(state.pathParameters['id']!)),
  ),
];

GoRoute _page(String path, Widget child) => GoRoute(
      path: path,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          fadeSlidePage(context: context, state: state, child: child),
    );

/// Fetches a product by ID, then renders [ProductDetailPage].
class _ProductDetailRoute extends StatefulWidget {
  const _ProductDetailRoute({required this.productId});
  final String productId;

  @override
  State<_ProductDetailRoute> createState() => _ProductDetailRouteState();
}

class _ProductDetailRouteState extends State<_ProductDetailRoute> {
  Product? _product;
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await getIt<GetProduct>().call(widget.productId);
    if (!mounted) return;
    result.fold(
      (f) => setState(() => _failure = f),
      (p) => setState(() => _product = p),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failure != null) {
      return Scaffold(
        appBar: const RqAppBar(title: ''),
        body: RqErrorState(
          title: failureText(AppLocalizations.of(context)!, _failure!),
          retryLabel: AppLocalizations.of(context)!.retry,
          onRetry: () {
            setState(() => _failure = null);
            _load();
          },
        ),
      );
    }
    if (_product == null) {
      return const Scaffold(appBar: RqAppBar(title: ''), body: RqSkeletonPage(hero: true));
    }
    return BlocProvider<ProductsCubit>(
      create: (_) => getIt<ProductsCubit>()..load(),
      child: ProductDetailPage(
        productId: widget.productId,
        product: _product!,
      ),
    );
  }
}
