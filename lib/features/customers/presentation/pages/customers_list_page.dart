import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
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
      appBar: RaqimoAppBar(title: _isPicker ? 'Select customer' : 'Customers'),
      body: BlocBuilder<CustomersCubit, CustomersState>(
        builder: (BuildContext context, CustomersState state) {
          return switch (state) {
            CustomersLoading() => const Center(child: CircularProgressIndicator()),
            CustomersError(:final String message) => Center(child: Text(message)),
            CustomersLoaded(:final List<Customer> customers) when customers.isEmpty =>
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(Icons.people_outline, size: 48),
                      const SizedBox(height: 12),
                      const Text('No customers yet', textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _addCustomer(context),
                        child: const Text('Add your first customer'),
                      ),
                    ],
                  ),
                ),
              ),
            CustomersLoaded(:final List<Customer> customers) => ListView.separated(
                itemCount: customers.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int i) {
                  final Customer customer = customers[i];
                  return CustomerTile(
                    customer: customer,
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
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_add_customer',
        onPressed: () => _addCustomer(context),
        child: const Icon(Icons.person_add_outlined),
      ),
    );
  }
}
