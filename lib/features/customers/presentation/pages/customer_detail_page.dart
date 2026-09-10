import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../invoices/domain/entities/invoice_list_item.dart';
import '../../../invoices/presentation/pages/invoice_detail_page.dart';
import '../../../invoices/presentation/widgets/invoice_status_chip.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_statement.dart';
import '../cubit/customer_detail_cubit.dart';
import '../cubit/customer_detail_state.dart';

class CustomerDetailPage extends StatelessWidget {
  const CustomerDetailPage({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<CustomerDetailCubit>()..load(customerId),
      child: const _CustomerDetailView(),
    );
  }
}

class _CustomerDetailView extends StatelessWidget {
  const _CustomerDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerDetailCubit, CustomerDetailState>(
      builder: (context, state) => switch (state) {
        CustomerDetailLoading() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        CustomerDetailError(:final message) => Scaffold(
            appBar: const RaqimoAppBar(title: 'Customer'),
            body: Center(child: Text(message)),
          ),
        CustomerDetailLoaded(:final statement) =>
          _LoadedView(statement: statement),
      },
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({required this.statement});
  final CustomerStatement statement;

  @override
  Widget build(BuildContext context) {
    final customer = statement.customer;
    final totals = statement.totals;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: RaqimoAppBar(title: customer.name),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              _ContactCard(customer: customer, isDark: isDark),
              const SizedBox(height: 12),
              _TotalsCard(totals: totals, currency: customer.currency, isDark: isDark),
              const SizedBox(height: 16),
              Text('Invoices (${totals.invoiceCount})',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
            ]),
          ),
          if (statement.invoices.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text('No invoices yet.')),
            )
          else
            SliverList.separated(
              itemCount: statement.invoices.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, i) =>
                  _InvoiceRow(invoice: statement.invoices[i]),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.customer, required this.isDark});
  final Customer customer;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (customer.code != null)
          Text(customer.code!,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppColors.brand)),
        const SizedBox(height: 4),
        Text(customer.name, style: Theme.of(context).textTheme.titleMedium),
        if (customer.company != null) ...[
          const SizedBox(height: 2),
          Text(customer.company!,
              style: Theme.of(context).textTheme.bodySmall),
        ],
        if (customer.phone != null || customer.email != null) ...[
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 8),
        ],
        if (customer.phone != null)
          _InfoRow(icon: Icons.phone_outlined, text: customer.phone!),
        if (customer.email != null)
          _InfoRow(icon: Icons.email_outlined, text: customer.email!),
        if (customer.address != null)
          _InfoRow(icon: Icons.location_on_outlined, text: customer.address!),
        if (customer.taxNumber != null)
          _InfoRow(icon: Icons.receipt_outlined, text: 'TRN: ${customer.taxNumber!}'),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ]),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard(
      {required this.totals, required this.currency, required this.isDark});
  final CustomerTotals totals;
  final String currency;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(children: [
        Row(children: [
          _StatItem(
            label: 'Invoiced',
            value: formatMoney(totals.invoiced, currencyCode: currency),
          ),
          _StatItem(
            label: 'Collected',
            value: formatMoney(totals.collected, currencyCode: currency),
            color: AppColors.positive,
          ),
          _StatItem(
            label: 'Outstanding',
            value: formatMoney(totals.outstanding, currencyCode: currency),
            color: totals.outstanding > 0 ? AppColors.negative : null,
          ),
        ]),
      ]),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.invoice});
  final InvoiceListItem invoice;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(invoice.invoiceNumber),
      subtitle: Text(DateFormat('MMM d, y').format(invoice.issuedAt)),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(formatMoney(invoice.total, currencyCode: invoice.currencyCode),
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          InvoiceStatusChip(status: invoice.status),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceDetailPage(invoiceId: invoice.id),
        ),
      ),
    );
  }
}
