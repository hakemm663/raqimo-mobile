import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/whatsapp.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crm/presentation/widgets/crm_parts.dart' show reach;
import '../../domain/purchasing.dart';
import '../cubit/purchasing_cubits.dart';
import '../widgets/purchase_text.dart';
import 'receive_page.dart';

/// One order to a supplier: from draft, over approval, to what arrived.
class PurchaseOrderPage extends StatelessWidget {
  const PurchaseOrderPage({required this.orderId, super.key});
  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<PurchaseOrderCubit>(
        create: (_) => getIt<PurchaseOrderCubit>(param1: orderId)..load(),
        child: Builder(
          builder: (BuildContext context) => LiveRefresh(
            routes: const <String>{'purchasing', 'inventory'},
            onNews: () => context.read<PurchaseOrderCubit>().load(quiet: true),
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
  bool _busy = false;

  Future<void> _set(PurchaseStatus status) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final Failure? f = await context.read<PurchaseOrderCubit>().setStatus(status);
    if (!mounted) return;
    setState(() => _busy = false);
    if (f != null) return AppSnackbar.error(context, failureText(l, f));
    AppSnackbar.success(
      context,
      status == PurchaseStatus.sent ? l.poMarkedSent : purchaseStatusText(l, status).$1,
    );
  }

  Future<void> _cancel() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.poCancelAsk,
      message: l.poCancelBody,
      confirmLabel: l.poCancel,
      cancelLabel: l.poKeep,
      destructive: true,
    );
    if ((yes ?? false) && mounted) await _set(PurchaseStatus.cancelled);
  }

  Future<void> _receive(PurchaseOrder o) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Received? r = await Navigator.of(context, rootNavigator: true)
        .push<Received>(MaterialPageRoute<Received>(builder: (_) => ReceivePage(orderId: o.id)));
    if (!mounted) return;
    final PurchaseOrderCubit cubit = context.read<PurchaseOrderCubit>();
    if (r == null) return cubit.load(quiet: true);
    cubit.show(r.order);
    final double before = o.lines.fold<double>(0, (double s, PurchaseLine i) => s + i.received);
    final double after = r.order.lines.fold<double>(0, (double s, PurchaseLine i) => s + i.received);
    r.again
        ? AppSnackbar.info(context, l.rcvTwice)
        : AppSnackbar.success(context, after > before ? l.rcvDone : l.rcvDamagedDone);
  }

  Widget? _bar(PurchaseView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (!v.canWrite) return null;
    final PurchaseOrder o = v.order;
    return switch (o.status) {
      PurchaseStatus.draft when v.canApprove => RqActionBar(
          primary: RqButton.primary(
              label: l.poApprove, loading: _busy, onPressed: _busy ? null : () => _set(PurchaseStatus.approved)),
        ),
      PurchaseStatus.approved => RqActionBar(
          secondary: o.supplierPhone == null
              ? null
              : RqButton.secondary(
                  label: l.poWrite,
                  svg: 'assets/icons/whatsapp.svg',
                  onPressed: () => reach(context, whatsAppUri(purchaseMessage(l, o), phone: o.supplierPhone)),
                ),
          primary: RqButton.primary(
              label: l.poMarkSent, loading: _busy, onPressed: _busy ? null : () => _set(PurchaseStatus.sent)),
        ),
      PurchaseStatus.sent || PurchaseStatus.partReceived => RqActionBar(
          primary: RqButton.primary(
              label: l.poArrived, icon: Icons.inventory_outlined, onPressed: _busy ? null : () => _receive(o)),
        ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PurchaseView? v = context.select((PurchaseOrderCubit c) =>
        switch (c.state) { LoadDone<PurchaseView>(:final PurchaseView data) => data, _ => null });
    return Scaffold(
      appBar: RqAppBar(title: v?.order.number ?? l.buyTitle),
      bottomNavigationBar: v == null ? null : _bar(v),
      body: LoadBody<PurchaseOrderCubit, PurchaseView>(errorTitle: l.poOpenError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(PurchaseView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final PurchaseOrder o = v.order;
    final (String status, RqStatusTone tone) = purchaseStatusText(l, o.status);
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final bool late = o.isLate(DateTime.now());
    return <Widget>[
      pageBox(RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          RqStatusBadge(label: status, tone: tone),
          const SizedBox(height: AppSpacing.sm),
          Text(supplierName(l, o), style: AppTextStyles.title),
          Text(formatMoney(o.total, currencyCode: o.currency), style: AppTextStyles.headline),
          if (o.expectedOn case final DateTime day when o.status.isOpen)
            Text(
              late ? l.poLate(formatDate(day)) : l.poExpected(formatDate(day)),
              style: late ? small?.copyWith(color: AppColors.warning.ink(context)) : small,
            ),
          if (o.reason case final String r) Text(isolateText(r), style: small),
          if (o.status == PurchaseStatus.draft && !v.canApprove) Text(l.poWaitsApproval, style: small),
        ]),
      )),
      pageBox(
        top: AppSpacing.lg,
        RqGroup(title: l.poItems, children: <Widget>[
          for (final PurchaseLine i in o.lines)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Text(isolateText(i.name), style: AppTextStyles.bodyStrong),
                      Text('${formatNumber(i.quantity)} × ${formatMoney(i.unitCost, currencyCode: o.currency)}',
                          style: small),
                      if (i.received > 0 || i.rejected > 0)
                        Text(
                          <String>[
                            l.poLineArrived(formatNumber(i.received), formatNumber(i.quantity)),
                            if (i.rejected > 0) l.poLineBad(formatNumber(i.rejected)),
                          ].join(' · '),
                          style: small?.copyWith(
                              color: (i.left > 0 ? AppColors.warning : AppColors.positive).ink(context)),
                        ),
                    ]),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(formatMoney(i.total, currencyCode: o.currency), style: AppTextStyles.body),
                ]),
              ),
            ),
        ]),
      ),
      if (o.receipts.isNotEmpty)
        pageBox(
          top: AppSpacing.lg,
          RqGroup(title: l.poReceipts, children: <Widget>[
            for (final PurchaseReceipt r in o.receipts)
              RqListRow(
                leading: const RqIconTile(icon: Icons.inventory_outlined, color: AppColors.positive),
                title: formatDateTime(r.at),
                subtitle: <String>[
                  l.poReceipt(formatNumber(r.good)),
                  if (r.bad > 0) l.poLineBad(formatNumber(r.bad)),
                ].join(' · '),
              ),
          ]),
        ),
      if (v.canWrite && o.status == PurchaseStatus.approved)
        pageBox(RqButton.secondary(label: l.poArrived, onPressed: _busy ? null : () => _receive(o))),
      if (v.canWrite && v.canApprove && o.status.canCancel)
        pageBox(RqButton.ghost(label: l.poCancel, onPressed: _busy ? null : _cancel)),
    ];
  }
}
