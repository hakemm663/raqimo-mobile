import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/purchasing.dart';
import '../cubit/purchasing_cubits.dart';
import '../widgets/purchasing_lists.dart';
import '../widgets/supplier_sheets.dart';
import 'new_purchase_page.dart';
import 'supplier_page.dart';

/// What to buy, what is on its way, and from whom.
class PurchasingPage extends StatelessWidget {
  const PurchasingPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<PurchasingCubit>(
        create: (_) => getIt<PurchasingCubit>()..load(),
        child: Builder(
          builder: (BuildContext context) => LiveRefresh(
            routes: const <String>{'purchasing', 'inventory', 'products', 'orders', 'pos'},
            onNews: () => context.read<PurchasingCubit>().load(quiet: true),
            child: const _View(),
          ),
        ),
      );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  static const int _orders = 1;
  static const int _suppliers = 2;
  int _tab = 0;

  void _again() => unawaited(context.read<PurchasingCubit>().load(quiet: true));

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) _again();
  }

  Future<void> _new(PurchasingData d, [BuySuggestion? from]) async {
    final PurchaseOrder? made = await Navigator.of(context, rootNavigator: true).push<PurchaseOrder>(
        MaterialPageRoute<PurchaseOrder>(builder: (_) => NewPurchasePage(suppliers: d.suppliers, from: from)));
    if (!mounted) return;
    _again();
    if (made == null) return;
    AppSnackbar.success(context, AppLocalizations.of(context)!.nwpSaved);
    setState(() => _tab = _orders);
    await _open('/purchasing/${made.id}');
  }

  Future<void> _newSupplier() async {
    final Supplier? s = await showSupplierForm(context);
    if (!mounted || s == null) return;
    _again();
    await _openSupplier(s.id);
  }

  Future<void> _openSupplier(String id) async {
    await Navigator.of(context, rootNavigator: true)
        .push<void>(MaterialPageRoute<void>(builder: (_) => SupplierPage(supplierId: id)));
    if (mounted) _again();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PurchasingData? d = context.select((PurchasingCubit c) =>
        switch (c.state) { LoadDone<PurchasingData>(:final PurchasingData data) => data, _ => null });
    return Scaffold(
      appBar: RqAppBar(title: l.buyTitle, actions: <Widget>[
        if (d != null && d.canWrite)
          RqIconChip(
            tooltip: _tab == _suppliers ? l.supNew : l.poNew,
            onTap: () => _tab == _suppliers ? _newSupplier() : _new(d),
            child: const Icon(Icons.add_rounded),
          ),
      ]),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xs),
          child: RqTabs(
            tabs: <String>[l.buyTab, l.buyOrders, l.buySuppliers],
            index: _tab,
            scrollable: MediaQuery.textScalerOf(context).scale(10) > 13,
            onChanged: (int i) => setState(() => _tab = i),
          ),
        ),
        Expanded(child: LoadBody<PurchasingCubit, PurchasingData>(errorTitle: l.buyError, slivers: _slivers)),
      ]),
    );
  }

  List<Widget> _slivers(PurchasingData d) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    Widget empty(IconData icon, String title, String hint, [String? action, VoidCallback? onAction]) =>
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: icon,
            title: title,
            message: hint,
            actionLabel: d.canWrite ? action : null,
            onAction: d.canWrite ? onAction : null,
          ),
        );
    Widget list(int count, Widget Function(int i) row) => SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          sliver: SliverList.separated(
            itemCount: count,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, int i) => row(i),
          ),
        );
    return <Widget>[
      if (_tab == 0)
        d.suggestions.isEmpty
            ? empty(Icons.check_circle_outline_rounded, l.buyNone, l.buyNoneHint)
            : list(
                d.suggestions.length,
                (int i) => SuggestionCard(d.suggestions[i],
                    onOrder: d.canWrite ? () => unawaited(_new(d, d.suggestions[i])) : null),
              )
      else if (_tab == _orders)
        d.orders.isEmpty
            ? empty(Icons.local_shipping_outlined, l.poNone, l.poNoneHint, l.poNew, () => unawaited(_new(d)))
            : list(d.orders.length,
                (int i) => PurchaseRow(d.orders[i], onTap: () => _open('/purchasing/${d.orders[i].id}')))
      else if (d.suppliers.isEmpty)
        empty(Icons.storefront_outlined, l.supNone, l.supNoneHint, l.supNew, _newSupplier)
      else
        pageBox(RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (final (int i, Supplier s) in d.suppliers.indexed) ...<Widget>[
              if (i > 0) const RqRowDivider(startInset: 68),
              RqListRow(
                leading: const RqIconTile(icon: Icons.storefront_outlined, color: AppColors.brandBlue),
                title: isolateText(s.name),
                subtitle: <String>[
                  if (s.contactName case final String n) isolateText(n),
                  s.phone == null ? l.supNoPhone : isolateText(s.phone!),
                ].join(' · '),
                onTap: () => _openSupplier(s.id),
              ),
            ],
          ]),
        )),
    ];
  }
}
