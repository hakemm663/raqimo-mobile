import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../../invoices/domain/entities/invoice_list_item.dart';
import '../../../invoices/presentation/pages/create_invoice_page.dart';
import '../../../invoices/presentation/pages/invoice_detail_page.dart';
import '../../../invoices/presentation/widgets/invoice_status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_statement.dart';
import '../cubit/customer_detail_cubit.dart';
import '../cubit/customer_detail_state.dart';
import 'create_customer_page.dart';

class CustomerDetailPage extends StatelessWidget {
  const CustomerDetailPage({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CustomerDetailCubit>()..load(customerId),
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
        CustomerDetailLoading() => const Scaffold(appBar: RqAppBar(title: ''), body: RqSkeletonPage(hero: true)),
        CustomerDetailError(:final message) => Scaffold(
            appBar: const RqAppBar(title: 'Customer'),
            body: Center(child: Text(message)),
          ),
        CustomerDetailLoaded(:final statement) =>
          _LoadedView(statement: statement),
        CustomerDetailOffline() => const Scaffold(
            body: Center(child: Text('No internet connection.')),
          ),
      },
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({required this.statement});
  final CustomerStatement statement;

  @override
  Widget build(BuildContext context) {
    final Customer customer = statement.customer;
    final CustomerTotals totals = statement.totals;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    // Use Arabic name if available and locale is Arabic.
    final String displayName =
        isAr && (customer.nameAr?.isNotEmpty ?? false) ? customer.nameAr! : customer.name;

    return Scaffold(
      appBar: RqAppBar(
        title: displayName,
        actions: <Widget>[
          RqIconChip(
            child: const Icon(Icons.edit_outlined),
            tooltip: isAr ? 'تعديل' : 'Edit',
            onTap: () async {
              final Customer? updated = await Navigator.of(context, rootNavigator: true).push<Customer>(
                MaterialPageRoute<Customer>(
                  builder: (_) => CreateCustomerPage(
                    initialCustomer: customer,
                    onCreated: (Customer c) => Navigator.of(context).pop(c),
                  ),
                ),
              );
              if (updated != null && context.mounted) {
                // ignore: use_build_context_synchronously
                unawaited(context.read<CustomerDetailCubit>().load(customer.id));
              }
            },
          ),
        ],
      ),
      body: RqRefresh(
        onRefresh: () => context.read<CustomerDetailCubit>().load(customer.id),
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList.list(children: <Widget>[
                // ── Contact card (name shown in app bar; card shows company
                //    + contact details only) ───────────────────────────────
                _ContactCard(customer: customer, isDark: isDark, hideName: true),
                const SizedBox(height: 12),
                // ── Action row: Call + WhatsApp, or Add phone CTA ───────
                if (customer.phone != null)
                  _ActionRow(customer: customer, isAr: isAr, currency: customer.currency,
                      totals: totals)
                else
                  _AddPhoneButton(customer: customer, isAr: isAr),
                const SizedBox(height: 12),
                // ── Totals ──────────────────────────────────────────────
                _TotalsCard(totals: totals, currency: customer.currency, isDark: isDark),
                const SizedBox(height: 16),
                // ── Invoices header ─────────────────────────────────────
                Text(
                  isAr
                      ? 'الفواتير (${totals.invoiceCount})'
                      : 'Invoices (${totals.invoiceCount})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
              ]),
            ),
            // ── Invoices list ────────────────────────────────────────────
            if (statement.invoices.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      isAr
                          ? 'لا فواتير لهذا العميل بعد.'
                          : 'No invoices for this customer yet.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: statement.invoices.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 16, endIndent: 16),
                itemBuilder: (BuildContext context, int i) =>
                    _InvoiceRow(invoice: statement.invoices[i], isAr: isAr),
              ),
            // ── "New invoice for this customer" CTA ─────────────────────
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  16, 16, 16, pageBottomPadding(context)),
              sliver: SliverToBoxAdapter(
                child: RaqimoButton.filled(
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  label: isAr ? 'فاتورة جديدة لهذا العميل' : 'New invoice for this customer',
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CreateInvoicePage(prefilledCustomer: customer),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.customer,
    required this.isDark,
    this.hideName = false,
  });
  final Customer customer;
  final bool isDark;
  /// When true, the name row is omitted — it is already in the app bar.
  final bool hideName;

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final String displayName = isAr && (customer.nameAr?.isNotEmpty ?? false)
        ? customer.nameAr!
        : customer.name;
    // Show company only when it differs from the display name.
    final String? company = customer.company?.isNotEmpty == true &&
            customer.company != customer.name
        ? customer.company
        : null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        if (customer.code != null)
          Text(customer.code!,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppColors.brand)),
        if (!hideName) ...<Widget>[
          const SizedBox(height: 4),
          Text(displayName,
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis),
        ],
        if (company != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(company,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis),
        ],
        if (customer.phone != null || customer.email != null || customer.address != null) ...<Widget>[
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
          _InfoRow(
              icon: Icons.receipt_outlined,
              text: 'TRN: ${customer.taxNumber!}'),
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
      child: Row(children: <Widget>[
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }
}

/// Shown when the customer has no phone number.
class _AddPhoneButton extends StatelessWidget {
  const _AddPhoneButton({required this.customer, required this.isAr});
  final Customer customer;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.phone_outlined),
      label: Text(AppLocalizations.of(context)!.customerAddPhone),
      onPressed: () async {
        final Customer? updated = await Navigator.of(context, rootNavigator: true)
            .push<Customer>(
          MaterialPageRoute<Customer>(
            builder: (_) => CreateCustomerPage(
              initialCustomer: customer,
              onCreated: (Customer c) => Navigator.of(context).pop(c),
            ),
          ),
        );
        if (updated != null && context.mounted) {
          // ignore: use_build_context_synchronously
          unawaited(context.read<CustomerDetailCubit>().load(customer.id));
        }
      },
    );
  }
}

/// Call + WhatsApp action row — mirrors the web CustomerSheet action grid.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.customer,
    required this.isAr,
    required this.currency,
    required this.totals,
  });

  final Customer customer;
  final bool isAr;
  final String currency;
  final CustomerTotals totals;

  String _buildWhatsAppMessage(BuildContext context) {
    final String name = isAr && (customer.nameAr?.isNotEmpty ?? false)
        ? customer.nameAr!
        : customer.name;
    if (totals.outstanding > 0) {
      final String amount =
          formatMoney(totals.outstanding, currencyCode: currency);
      return isAr
          ? 'مرحبًا $name، نذكّرك بأن المبلغ المستحق لدينا هو $amount. شكرًا لك.'
          : 'Hi $name, a friendly reminder that $amount is currently outstanding. Thank you.';
    }
    return isAr ? 'مرحبًا $name' : 'Hi $name';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool hasPhone = customer.phone != null;
    final bool hasWhatsApp = hasPhone;

    return Row(
      children: <Widget>[
        // Call button
        Expanded(
          child: _ActionButton(
            icon: Icons.phone_outlined,
            label: isAr ? 'اتصال' : 'Call',
            iconColor: AppColors.positive,
            isDark: isDark,
            onTap: hasPhone
                ? () async {
                    final Uri uri = Uri(
                        scheme: 'tel',
                        path: customer.phone!.replaceAll(' ', ''));
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    } else if (context.mounted) {
                      AppSnackbar.error(
                        context,
                        isAr ? 'لا يمكن إجراء المكالمة' : 'Cannot make call',
                      );
                    }
                  }
                : null,
          ),
        ),
        const SizedBox(width: 10),
        // WhatsApp reminder button
        Expanded(
          child: _ActionButton(
            icon: Icons.chat_outlined,
            label: totals.outstanding > 0
                ? (isAr ? 'تذكير واتساب' : 'WhatsApp reminder')
                : 'WhatsApp',
            iconColor: AppColors.positive,
            tint: AppColors.positive,
            isDark: isDark,
            onTap: hasWhatsApp
                ? () async {
                    final String msg = _buildWhatsAppMessage(context);
                    final Uri uri = whatsAppUri(msg, phone: customer.phone);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    } else if (context.mounted) {
                      AppSnackbar.error(
                        context,
                        isAr ? 'تعذر فتح واتساب' : 'Could not open WhatsApp',
                      );
                    }
                  }
                : null,
          ),
        ),
      ],
    );
  }
}

/// A single action tile used in [_ActionRow].
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isDark,
    this.iconColor,
    this.tint,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isDark;
  final Color? iconColor;
  final Color? tint; // tinted background
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = tint != null
        ? tint!.withValues(alpha: isDark ? 0.14 : 0.10)
        : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04));
    final Color border = tint != null
        ? tint!.withValues(alpha: 0.22)
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final Color textColor = tint ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return Opacity(
      opacity: onTap == null ? 0.4 : 1.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 16, color: iconColor ?? textColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(children: <Widget>[
        _StatItem(
          label: isAr ? 'الفواتير' : 'Invoiced',
          value: formatMoney(totals.invoiced, currencyCode: currency),
        ),
        _StatItem(
          label: isAr ? 'المدفوع' : 'Paid',
          value: formatMoney(totals.collected, currencyCode: currency),
          color: AppColors.positive,
        ),
        _StatItem(
          label: isAr ? 'المستحق' : 'Owes',
          value: formatMoney(totals.outstanding, currencyCode: currency),
          color: totals.outstanding > 0 ? AppColors.warning : null,
        ),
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
      child: Column(children: <Widget>[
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
  const _InvoiceRow({required this.invoice, required this.isAr});
  final InvoiceListItem invoice;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(invoice.invoiceNumber),
      subtitle: Text(formatDate(invoice.issuedAt)),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(formatMoney(invoice.total, currencyCode: invoice.currencyCode),
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          InvoiceStatusChip(status: invoice.status),
        ],
      ),
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceDetailPage(invoiceId: invoice.id),
        ),
      ),
    );
  }
}
