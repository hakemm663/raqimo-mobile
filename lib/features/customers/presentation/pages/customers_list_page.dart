import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/business/business_context.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/customer.dart';
import '../cubit/customers_cubit.dart';
import '../cubit/customers_state.dart';
import '../widgets/customer_tile.dart';
import 'create_customer_page.dart';
import 'customer_detail_page.dart';

/// Doubles as both the standalone "browse all customers" screen and the
/// customer-picker used from Create Invoice — pass [onSelect] for picker
/// mode (tapping a row, or creating a new one, pops with that customer).
class CustomersListPage extends StatelessWidget {
  const CustomersListPage({this.onSelect, super.key});

  final ValueChanged<Customer>? onSelect;

  /// The list body without a Scaffold — for embedding inside a tab view.
  static Widget tabBody() => BlocProvider<CustomersCubit>(
        create: (_) => getIt<CustomersCubit>()..load(),
        child: const _CustomersTabBody(),
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CustomersCubit>(
      create: (_) => getIt<CustomersCubit>()..load(),
      child: _CustomersListView(onSelect: onSelect),
    );
  }
}

class _CustomersListView extends StatelessWidget {
  const _CustomersListView({this.onSelect});

  final ValueChanged<Customer>? onSelect;

  bool get _isPicker => onSelect != null;

  Future<void> _addCustomer(BuildContext context) async {
    final CustomersCubit cubit = context.read<CustomersCubit>();
    final Customer? created = await Navigator.of(context, rootNavigator: true).push<Customer>(
      MaterialPageRoute<Customer>(
        builder: (_) => CreateCustomerPage(
          onCreated: _isPicker ? onSelect : null,
        ),
      ),
    );
    if (created == null) return;
    if (_isPicker) {
      // onCreated already handed the customer back and popped this page
      // too (see CreateCustomerPage) — nothing left to do here.
      return;
    }
    cubit.prepend(created);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RqAppBar(
        title: _isPicker
            ? AppLocalizations.of(context)!.selectCustomerTitle
            : AppLocalizations.of(context)!.customersTitle,
        actions: <Widget>[
          RqIconChip(
            tooltip: AppLocalizations.of(context)!.navCreate,
            child: const Icon(Icons.add_rounded),
            onTap: () => _addCustomer(context),
          ),
        ],
      ),
      body: BlocBuilder<CustomersCubit, CustomersState>(
        builder: (BuildContext context, CustomersState state) {
          return switch (state) {
            CustomersLoading() =>
              const RqSkeletonPage(),
            CustomersError(:final String message) => RqErrorState(
                title: AppLocalizations.of(context)!.loadCustomersError,
                message: message,
                retryLabel: AppLocalizations.of(context)!.retry,
                onRetry: () => context.read<CustomersCubit>().load(),
              ),
            CustomersOffline() => RqErrorState.offline(
                title: AppLocalizations.of(context)!.offlineStateTitle,
                message: AppLocalizations.of(context)!.offlineStateBody,
                retryLabel: AppLocalizations.of(context)!.retry,
                onRetry: () => context.read<CustomersCubit>().load(),
              ),
            CustomersEmpty() => RqEmptyState(
                icon: Icons.people_outline,
                title: AppLocalizations.of(context)!.noCustomersYet,
                actionLabel: AppLocalizations.of(context)!.addFirstCustomer,
                onAction: () => _addCustomer(context),
              ),
            CustomersLoaded(:final List<Customer> customers) =>
              ListView.builder(
                padding: EdgeInsets.only(
                    top: 4,
                    bottom: pageBottomPadding(context)),
                itemCount: customers.length,
                itemBuilder: (BuildContext context, int i) {
                  final Customer customer = customers[i];
                  return CustomerTile(
                    customer: customer,
                    currency: getIt<BusinessContextCubit>().currencyCode,
                    onTap: _isPicker
                        ? () {
                            onSelect!(customer);
                            Navigator.of(context).pop();
                          }
                        : () => Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CustomerDetailPage(
                                    customerId: customer.id),
                              ),
                            ),
                  );
                },
              ),
          };
        },
      ),
      // Lift FAB above the floating nav pill — AppShell's extendBody:true means
      // nested Scaffolds run under the pill.  Use the shared clearance helper.
    );
  }
}

/// Slim body for the Sales > Customers tab — no Scaffold, no app bar.
class _CustomersTabBody extends StatelessWidget {
  const _CustomersTabBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomersCubit, CustomersState>(
      builder: (BuildContext context, CustomersState state) {
        return switch (state) {
          CustomersLoading() =>
            const RqSkeletonPage(),
          CustomersError(:final String message) => RqErrorState(
              title: AppLocalizations.of(context)!.loadCustomersError,
              message: message,
              retryLabel: AppLocalizations.of(context)!.retry,
              onRetry: () => context.read<CustomersCubit>().load(),
            ),
          CustomersOffline() => RqErrorState.offline(
              title: AppLocalizations.of(context)!.offlineStateTitle,
              message: AppLocalizations.of(context)!.offlineStateBody,
              retryLabel: AppLocalizations.of(context)!.retry,
              onRetry: () => context.read<CustomersCubit>().load(),
            ),
          CustomersEmpty() => RqEmptyState(
              icon: Icons.people_outline,
              title: AppLocalizations.of(context)!.noCustomersYet,
              actionLabel: AppLocalizations.of(context)!.addFirstCustomer,
              onAction: () => Navigator.of(context, rootNavigator: true).push<Customer>(
                MaterialPageRoute<Customer>(
                  builder: (_) => const CreateCustomerPage(),
                ),
              ),
            ),
          CustomersLoaded(:final List<Customer> customers) =>
            ListView.builder(
              padding: EdgeInsets.only(
                  top: 4, bottom: pageBottomPadding(context)),
              itemCount: customers.length,
              itemBuilder: (BuildContext context, int i) {
                final Customer customer = customers[i];
                return CustomerTile(
                  customer: customer,
                  currency: getIt<BusinessContextCubit>().currencyCode,
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CustomerDetailPage(customerId: customer.id),
                    ),
                  ),
                );
              },
            ),
        };
      },
    );
  }
}
