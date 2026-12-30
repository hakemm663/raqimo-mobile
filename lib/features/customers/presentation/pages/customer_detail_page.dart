import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/presentation/widgets/consent_card.dart';
import '../../../crm/presentation/widgets/crm_parts.dart' show reach;
import '../../../invoices/domain/entities/invoice_list_item.dart';
import '../../../invoices/presentation/pages/invoice_detail_page.dart';
import '../../../invoices/presentation/widgets/invoice_tile.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_statement.dart';
import '../cubit/customer_detail_cubit.dart';
import '../cubit/customer_detail_state.dart';
import 'create_customer_page.dart';

/// What a customer owes, how to reach them, and their invoices.
class CustomerDetailPage extends StatelessWidget {
  const CustomerDetailPage({required this.customerId, super.key});
  final String customerId;

  @override
  Widget build(BuildContext context) => BlocProvider<CustomerDetailCubit>(
        create: (_) => getIt<CustomerDetailCubit>()..load(customerId),
        child: const CustomerDetailView(),
      );
}

@visibleForTesting
class CustomerDetailView extends StatelessWidget {
  const CustomerDetailView({super.key});

  Future<void> _push(BuildContext context, Widget page) async {
    final CustomerDetailCubit cubit = context.read<CustomerDetailCubit>();
    await Navigator.of(context, rootNavigator: true).push<Object?>(MaterialPageRoute<Object?>(builder: (_) => page));
    if (context.mounted) await cubit.load(cubit.customerId, quiet: true);
  }

  Future<void> _newInvoice(BuildContext context, Customer customer) async {
    final CustomerDetailCubit cubit = context.read<CustomerDetailCubit>();
    await context.push('/invoices/new', extra: customer);
    if (context.mounted) await cubit.load(cubit.customerId, quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<CustomerDetailCubit, CustomerDetailState>(
      builder: (BuildContext context, CustomerDetailState state) {
        final CustomerStatement? s = state is CustomerDetailLoaded ? state.statement : null;
        return Scaffold(
          appBar: RqAppBar(
            title: s == null ? l.customer : isolateText(s.customer.nameFor(l.localeName)),
            actions: s == null
                ? null
                : <Widget>[
                    RqIconChip(
                      tooltip: l.custEdit,
                      onTap: () => _push(context, CreateCustomerPage(initialCustomer: s.customer)),
                      child: const Icon(Icons.edit_outlined),
                    ),
                  ],
          ),
          bottomNavigationBar: s == null
              ? null
              : RqActionBar(
                  primary: RqButton.primary(
                    label: l.custNewInvoice,
                    icon: Icons.add_rounded,
                    onPressed: () => _newInvoice(context, s.customer),
                  ),
                ),
          body: switch (state) {
            CustomerDetailLoading() => const RqSkeletonPage(hero: true),
            CustomerDetailError(:final String message) => RqErrorState(
                title: l.custLoadError,
                message: message,
                retryLabel: l.retry,
                onRetry: context.read<CustomerDetailCubit>().retry,
              ),
            CustomerDetailOffline() => RqErrorState.offline(
                title: l.offlineStateTitle,
                message: l.offlineStateBody,
                retryLabel: l.retry,
                onRetry: context.read<CustomerDetailCubit>().retry,
              ),
            CustomerDetailLoaded(:final CustomerStatement statement) => _body(context, l, statement),
          },
        );
      },
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, CustomerStatement s) {
    final Customer c = s.customer;
    final CustomerTotals t = s.totals;
    final String name = c.nameFor(l.localeName);
    String money(double v) => formatMoney(v, currencyCode: c.currency);
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    return RqRefresh(
      onRefresh: () => context.read<CustomerDetailCubit>().load(c.id, quiet: true),
      child: ListView(
        padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl),
        children: <Widget>[
          RqHeroCard(label: l.custOwes, amount: money(t.outstanding), subValues: <RqHeroSubValue>[
            RqHeroSubValue(label: l.custInvoiced, value: money(t.invoiced)),
            RqHeroSubValue(label: l.paid, value: money(t.collected)),
          ]),
          gap,
          RqGroup(title: l.custContact, children: <Widget>[
            if (c.phone case final String phone) ...<Widget>[
              RqListRow(
                leading: const RqIconTile(svg: 'assets/icons/whatsapp.svg', color: AppColors.positive),
                title: t.outstanding > 0 ? l.ownerActionRemind : l.empWhatsapp,
                subtitle: isolateText(phone),
                onTap: () => reach(
                  context,
                  whatsAppUri(
                    t.outstanding > 0 ? l.custRemindText(name, money(t.outstanding)) : l.custHello(name),
                    phone: phone,
                  ),
                ),
              ),
              RqListRow(
                leading: const RqIconTile(icon: Icons.phone_outlined, color: AppColors.brandTeal),
                title: l.empCall,
                subtitle: isolateText(phone),
                onTap: () => reach(context, Uri(scheme: 'tel', path: phone.replaceAll(' ', ''))),
              ),
            ] else
              RqListRow(
                leading: const RqIconTile(icon: Icons.add_call, color: AppColors.brandTeal),
                title: l.customerAddPhone,
                onTap: () => _push(context, CreateCustomerPage(initialCustomer: c)),
              ),
            if (c.email case final String email)
              RqListRow(
                leading: const RqIconTile(icon: Icons.mail_outline_rounded, color: AppColors.brandBlue),
                title: l.empEmail,
                subtitle: isolateText(email),
                onTap: () => reach(context, Uri(scheme: 'mailto', path: email)),
              ),
            for (final (IconData icon, String title, String? value) in <(IconData, String, String?)>[
              (Icons.apartment_rounded, l.custCompany, c.company == c.name ? null : c.company),
              (Icons.location_on_outlined, l.custAddress, c.address),
              (Icons.receipt_outlined, l.custTax, c.taxNumber),
            ])
              if (value != null)
                RqListRow(
                  leading: RqIconTile(icon: icon, color: AppColors.brandBlue),
                  title: title,
                  subtitle: isolateText(value),
                ),
          ]),
          gap,
          RqGroup(title: '${l.invoicesTitle} · ${formatNumber(t.invoiceCount)}', children: <Widget>[
            if (s.invoices.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l.custNoInvoices, style: Theme.of(context).textTheme.bodySmall),
              ),
            for (final InvoiceListItem i in s.invoices)
              InvoiceTile(invoice: i, onTap: () => _push(context, InvoiceDetailPage(invoiceId: i.id))),
          ]),
          gap,
          ConsentCard(customerId: c.id),
        ],
      ),
    );
  }
}
