import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/presentation/widgets/crm_parts.dart' show ReachButtons;
import '../../domain/purchasing.dart';
import '../cubit/purchasing_cubits.dart';
import '../widgets/supplier_sheets.dart';

/// How to reach a supplier, and what they sell at what price.
class SupplierPage extends StatelessWidget {
  const SupplierPage({required this.supplierId, super.key});
  final String supplierId;

  @override
  Widget build(BuildContext context) => BlocProvider<SupplierCubit>(
        create: (_) => getIt<SupplierCubit>(param1: supplierId)..load(),
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _saved(BuildContext context, Future<bool> Function() sheet) async {
    if (!await sheet() || !context.mounted) return;
    AppSnackbar.success(context, AppLocalizations.of(context)!.supSaved);
    await context.read<SupplierCubit>().load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final SupplierView? v = context.select(
        (SupplierCubit c) => switch (c.state) { LoadDone<SupplierView>(:final SupplierView data) => data, _ => null });
    return Scaffold(
      appBar: RqAppBar(title: v == null ? l.nwpSupplier : isolateText(v.supplier.name), actions: <Widget>[
        if (v != null && v.canWrite)
          RqIconChip(
            tooltip: l.supEdit,
            onTap: () => _saved(context, () async => await showSupplierForm(context, supplier: v.supplier) != null),
            child: const Icon(Icons.edit_outlined),
          ),
      ]),
      body: LoadBody<SupplierCubit, SupplierView>(
        errorTitle: l.supOpenError,
        slivers: (SupplierView v) => _slivers(context, l, v),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context, AppLocalizations l, SupplierView v) {
    final Supplier s = v.supplier;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final String currency = getIt<BusinessContextCubit>().currencyCode;
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(isolateText(s.name), style: AppTextStyles.title),
          if (s.contactName case final String n) Text(isolateText(n), style: AppTextStyles.body),
          if (s.paymentTerms case final String t) Text(isolateText(t), style: small),
          const SizedBox(height: AppSpacing.md),
          if (s.phone == null && s.email == null)
            Text(l.supNoPhone, style: small)
          else
            ReachButtons(phone: s.phone, email: s.email),
        ]),
      )),
      pageBox(
        top: AppSpacing.lg,
        RqGroup(title: l.supSells, children: <Widget>[
          if (s.products.isEmpty)
            Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.supSellsNone, style: small)),
          for (final SupplierProduct p in s.products)
            RqListRow(
              leading: const RqIconTile(icon: Icons.inventory_2_outlined, color: AppColors.brandBlue),
              title: isolateText(p.name),
              subtitle: '${formatMoney(p.unitCost, currencyCode: currency)} · ${l.supDaysOf(formatNumber(p.leadDays))}',
              showChevron: v.canWrite,
              onTap: v.canWrite ? () => _saved(context, () => showSupplierProduct(context, s.id, product: p)) : null,
            ),
        ]),
      ),
      if (v.canWrite)
        pageBox(RqButton.secondary(
          label: l.nwpAdd,
          icon: Icons.add_rounded,
          onPressed: () => _saved(context, () => showSupplierProduct(context, s.id)),
        )),
    ];
  }
}
