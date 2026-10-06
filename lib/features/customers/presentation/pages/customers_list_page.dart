import 'package:flutter/material.dart';
import '../../../../core/business/business_context.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/gradient_fab.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';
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
    final Customer? created = await Navigator.of(context).push<Customer>(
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
      // Use RaqimoAppBar (not RaqimoHeader) — this is a pushed route, so the
      // brand cluster (theme·bell·AR) must not appear; a back button + title is
      // all that belongs here (CLAUDE.md §P1-2).
      appBar: RaqimoAppBar(
        title: _isPicker
            ? AppLocalizations.of(context)!.selectCustomerTitle
            : AppLocalizations.of(context)!.customersTitle,
      ),
      body: BlocBuilder<CustomersCubit, CustomersState>(
        builder: (BuildContext context, CustomersState state) {
          return switch (state) {
            CustomersLoading() =>
              const Center(child: CircularProgressIndicator()),
            CustomersError(:final String message) =>
              Center(child: Text(message)),
            CustomersLoaded(:final List<Customer> customers)
                when customers.isEmpty =>
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(Icons.people_outline, size: 48),
                      const SizedBox(height: 12),
                      Text(AppLocalizations.of(context)!.noCustomersYet,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      RaqimoButton.filled(
                        onPressed: () => _addCustomer(context),
                        label: AppLocalizations.of(context)!.addFirstCustomer,
                        icon: const Icon(Icons.person_add_outlined, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            CustomersLoaded(:final List<Customer> customers) =>
              ListView.builder(
                padding: EdgeInsets.only(
                    top: 4,
                    bottom: RaqimoBottomNavBar.listClearance(context)),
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
                        : () => Navigator.of(context).push(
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
      floatingActionButton: Padding(
        padding: RaqimoBottomNavBar.fabPadding(context),
        child: GradientFab(
          heroTag: 'fab_add_customer',
          icon: Icons.person_add_outlined,
          onPressed: () => _addCustomer(context),
        ),
      ),
    );
  }
}
