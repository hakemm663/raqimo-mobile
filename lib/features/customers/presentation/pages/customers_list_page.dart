import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/customer.dart';
import '../../domain/find_customers.dart';
import '../cubit/customers_cubit.dart';
import '../cubit/customers_state.dart';
import '../widgets/customer_tile.dart';
import 'create_customer_page.dart';
import 'customer_detail_page.dart';

/// Opens the customers to choose one, or to add one and choose it. Null when
/// closed.
Future<Customer?> pickCustomer(BuildContext context) => Navigator.of(context, rootNavigator: true)
    .push<Customer>(MaterialPageRoute<Customer>(builder: (_) => const CustomersListPage(picks: true)));

/// All customers. With [picks] a tap answers with the customer instead of
/// opening it; see [pickCustomer].
class CustomersListPage extends StatelessWidget {
  const CustomersListPage({this.picks = false, super.key});
  final bool picks;

  /// The list without a page around it, for a tab.
  static Widget tabBody() => BlocProvider<CustomersCubit>(
        create: (_) => getIt<CustomersCubit>()..load(),
        child: const _CustomersBody(picks: false),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocProvider<CustomersCubit>(
      create: (_) => getIt<CustomersCubit>()..load(),
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          appBar: RqAppBar(title: picks ? l.selectCustomerTitle : l.customersTitle, actions: <Widget>[
            RqIconChip(
              tooltip: l.createNewCustomer,
              onTap: () => _add(context, picks: picks),
              child: const Icon(Icons.add_rounded),
            ),
          ]),
          body: _CustomersBody(picks: picks),
        ),
      ),
    );
  }
}

Future<void> _add(BuildContext context, {required bool picks}) async {
  final Customer? c = await Navigator.of(context, rootNavigator: true)
      .push<Customer>(MaterialPageRoute<Customer>(builder: (_) => const CreateCustomerPage()));
  if (c == null || !context.mounted) return;
  if (picks) return Navigator.of(context).pop(c);
  await context.read<CustomersCubit>().load(quiet: true);
}

class _CustomersBody extends StatefulWidget {
  const _CustomersBody({required this.picks});
  final bool picks;

  @override
  State<_CustomersBody> createState() => _CustomersBodyState();
}

class _CustomersBodyState extends State<_CustomersBody> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(Customer c) async {
    if (widget.picks) return Navigator.of(context).pop(c);
    await Navigator.of(context, rootNavigator: true)
        .push<void>(MaterialPageRoute<void>(builder: (_) => CustomerDetailPage(customerId: c.id)));
    if (mounted) await context.read<CustomersCubit>().load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<CustomersCubit, CustomersState>(
      builder: (BuildContext context, CustomersState state) => switch (state) {
        CustomersLoading() => const RqSkeletonPage(),
        CustomersError(:final String message) => RqErrorState(
            title: l.loadCustomersError,
            message: message,
            retryLabel: l.retry,
            onRetry: () => context.read<CustomersCubit>().load(),
          ),
        CustomersOffline() => RqErrorState.offline(
            title: l.offlineStateTitle,
            message: l.offlineStateBody,
            retryLabel: l.retry,
            onRetry: () => context.read<CustomersCubit>().load(),
          ),
        CustomersEmpty() => RqEmptyState(
            icon: Icons.people_outline_rounded,
            title: l.noCustomersYet,
            actionLabel: l.addFirstCustomer,
            onAction: () => _add(context, picks: widget.picks),
          ),
        CustomersLoaded(:final List<Customer> customers) => _list(l, customers),
      },
    );
  }

  Widget _list(AppLocalizations l, List<Customer> all) {
    final List<Customer> shown = findCustomers(all, _search.text);
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    return RqRefresh(
      onRefresh: () => context.read<CustomersCubit>().load(quiet: true),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            sliver: SliverToBoxAdapter(
              child: RqSearchField(
                controller: _search,
                hint: l.crmSearchContacts,
                onChanged: (_) => setState(() {}),
                onClear: () => setState(_search.clear),
              ),
            ),
          ),
          if (shown.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: RqEmptyState(icon: Icons.search_off_rounded, title: l.crmNoContacts),
            ),
          SliverPadding(
            padding: EdgeInsets.only(bottom: pageBottomPadding(context)),
            sliver: SliverList.separated(
              itemCount: shown.length,
              separatorBuilder: (_, __) => const RqRowDivider(startInset: 68),
              itemBuilder: (_, int i) =>
                  CustomerTile(customer: shown[i], currency: currency, onTap: () => _open(shown[i])),
            ),
          ),
        ],
      ),
    );
  }
}
