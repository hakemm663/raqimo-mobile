import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../customers/presentation/pages/customers_list_page.dart';
import '../../domain/entities/invoice_list_item.dart';
import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';
import '../widgets/invoice_tile.dart';
import 'create_invoice_page.dart';

class InvoicesListPage extends StatelessWidget {
  const InvoicesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InvoicesCubit>(
      create: (_) => getIt<InvoicesCubit>()..load(),
      child: const _InvoicesListView(),
    );
  }
}

class _InvoicesListView extends StatelessWidget {
  const _InvoicesListView();

  Future<void> _createInvoice(BuildContext context) async {
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const CreateInvoicePage()),
    );
    if (created == true && context.mounted) {
      await context.read<InvoicesCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RaqimoAppBar(
        title: 'Invoices',
        actions: <Widget>[
          IconButton(
            tooltip: 'Customers',
            icon: const Icon(Icons.people_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const CustomersListPage()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<InvoicesCubit, InvoicesState>(
        builder: (BuildContext context, InvoicesState state) {
          return switch (state) {
            InvoicesLoading() =>
              const Center(child: CircularProgressIndicator()),
            InvoicesError(:final String message) =>
              Center(child: Text(message)),
            InvoicesLoaded(:final List<InvoiceListItem> invoices)
                when invoices.isEmpty =>
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(Icons.receipt_long_outlined, size: 48),
                      const SizedBox(height: 12),
                      const Text('No invoices yet',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _createInvoice(context),
                        child: const Text('Create your first invoice'),
                      ),
                    ],
                  ),
                ),
              ),
            InvoicesLoaded(:final List<InvoiceListItem> invoices) =>
              RefreshIndicator(
                onRefresh: () => context.read<InvoicesCubit>().load(),
                child: ListView.separated(
                  itemCount: invoices.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (BuildContext context, int i) =>
                      InvoiceTile(invoice: invoices[i]),
                ),
              ),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_create_invoice',
        onPressed: () => _createInvoice(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
