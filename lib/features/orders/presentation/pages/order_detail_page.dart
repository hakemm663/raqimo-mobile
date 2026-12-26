import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../deliveries/presentation/pages/new_delivery_page.dart';
import '../../domain/entities/order.dart';
import '../cubit/order_detail_cubit.dart';
import '../widgets/order_checkout_sheet.dart';
import '../widgets/order_labels.dart';
import '../widgets/order_progress.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({required this.orderId, super.key});
  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<OrderDetailCubit>(
        create: (_) => getIt<OrderDetailCubit>()..load(orderId),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'orders', 'deliveries'},
            onNews: () => ctx.read<OrderDetailCubit>().refresh(),
            child: _View(orderId: orderId),
          ),
        ),
      );

  @visibleForTesting
  static Widget buildForTest(OrderDetailCubit cubit) =>
      BlocProvider<OrderDetailCubit>.value(value: cubit, child: const _View(orderId: 'o'));
}

class _View extends StatelessWidget {
  const _View({required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocConsumer<OrderDetailCubit, OrderDetailState>(
      listenWhen: (_, OrderDetailState s) => s is OrderDetailLoaded && s.error != null,
      listener: (BuildContext ctx, OrderDetailState s) {
        if (s case OrderDetailLoaded(:final error?)) AppSnackbar.error(ctx, failureText(l, error));
      },
      builder: (BuildContext ctx, OrderDetailState s) => Scaffold(
        appBar: RqAppBar(title: s is OrderDetailLoaded ? s.order.orderNumber : l.ordersTitle),
        bottomNavigationBar: s is OrderDetailLoaded && s.rights.write ? _bar(ctx, l, s) : null,
        body: switch (s) {
          OrderDetailLoading() => ListView(padding: AppSpacing.page, children: const <Widget>[
              RqSkeleton(height: 150, radius: 20),
              SizedBox(height: AppSpacing.md),
              RqSkeleton(height: 200, radius: 20),
            ]),
          OrderDetailFailed(:final failure) => RqErrorState(
              title: l.ordersLoadError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: () => ctx.read<OrderDetailCubit>().load(orderId),
            ),
          OrderDetailLoaded() => RqRefresh(
              onRefresh: ctx.read<OrderDetailCubit>().refresh,
              child: _Body(state: s),
            ),
        },
      ),
    );
  }

  static Widget? _bar(BuildContext context, AppLocalizations l, OrderDetailLoaded s) {
    final OrderDetailCubit cubit = context.read<OrderDetailCubit>();
    final OrderStatus? next = s.order.status.next;
    Future<void> invoice() async {
      final CheckoutChoice? c = await showOrderCheckout(context, s.order);
      if (c == null) return;
      final bool done = await (c.method == null ? cubit.payLater() : cubit.payNow(c.method!));
      if (done && context.mounted) AppSnackbar.success(context, c.method == null ? l.ordersInvoiced : l.ordersPaidDone);
    }

    Future<void> move() async {
      if (await confirmMove(context, next!)) await cubit.move(next);
    }

    final VoidCallback? onInvoice = s.busy ? null : invoice;
    if (next == null) {
      return s.order.needsInvoice
          ? RqActionBar(
              primary: RqButton.primary(
                  label: l.ordersInvoice, icon: Icons.receipt_long_outlined, loading: s.busy, onPressed: onInvoice))
          : null;
    }
    return RqActionBar(
      secondary: s.order.needsInvoice ? RqButton.secondary(label: l.ordersInvoice, onPressed: onInvoice) : null,
      primary: RqButton.primary(label: orderMove(l, next).$1, loading: s.busy, onPressed: s.busy ? null : move),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});
  final OrderDetailLoaded state;

  Future<void> _call(BuildContext context, String phone) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Uri uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    final bool opened = await canLaunchUrl(uri) && await launchUrl(uri);
    if (!opened && context.mounted) AppSnackbar.error(context, l.ordersCallFailed);
  }

  Future<void> _cancel(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CommerceOrder o = state.order;
    final OrderDetailCubit cubit = context.read<OrderDetailCubit>();
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.ordersCancelAsk,
      message: o.status == OrderStatus.draft
          ? l.ordersCancelDraftNote
          : o.invoiceId != null
              ? l.ordersCancelInvoiceNote
              : l.ordersCancelNote,
      confirmLabel: l.ordersCancel,
      cancelLabel: l.ordersKeep,
      destructive: true,
    );
    if (yes ?? false) await cubit.move(OrderStatus.cancelled);
  }

  Future<void> _courier(BuildContext context) async {
    final OrderDetailCubit cubit = context.read<OrderDetailCubit>();
    final bool? sent = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => NewDeliveryPage(orderId: state.order.id)));
    if ((sent ?? false) && !cubit.isClosed) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CommerceOrder o = state.order;
    final OrderRights rights = state.rights;
    final TextStyle soft = AppTextStyles.caption.copyWith(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary);
    final (String channel, IconData channelIcon) = orderChannel(l, o.channel);
    const EdgeInsets rows = EdgeInsets.symmetric(vertical: AppSpacing.sm);
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
      children: <Widget>[
        RqCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RqStatusBadge(label: orderStatusLabel(l, o.status), tone: orderStatusTone(o.status)),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(formatMoney(o.total, currencyCode: o.currency), style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.xs),
            Row(children: <Widget>[
              Icon(channelIcon, size: 16, color: soft.color),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text('$channel · ${formatDateTime(o.createdAt)}', style: soft)),
            ]),
            if (o.status != OrderStatus.draft && o.status != OrderStatus.cancelled) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              OrderProgress(status: o.status),
            ],
          ]),
        ),
        gap,
        RqCard(
          padding: rows,
          child: Column(children: <Widget>[
            RqListRow(
              leading: const RqIconTile(icon: Icons.person_outline_rounded, color: AppColors.brandTeal),
              title: isolateText(o.customerName ?? l.ordersNoCustomer),
              subtitle: o.customerPhone == null ? null : isolateText(o.customerPhone!),
              trailing: o.customerPhone == null
                  ? null
                  : RqIconChip(
                      tooltip: l.ordersCall,
                      onTap: () => _call(context, o.customerPhone!),
                      child: const Icon(Icons.phone_outlined),
                    ),
            ),
            if (o.invoiceId != null)
              RqListRow(
                leading: const RqIconTile(icon: Icons.receipt_long_outlined, color: AppColors.positive),
                title: l.ordersInvoiced,
                subtitle: rights.openInvoice ? l.ordersInvoiceOpen : null,
                onTap: rights.openInvoice ? () => context.push('/invoice/${o.invoiceId}') : null,
              ),
            if (rights.deliver && o.status.isToPrepare)
              RqListRow(
                leading: const RqIconTile(icon: Icons.local_shipping_outlined, color: AppColors.brandBlue),
                title: l.ordersCourier,
                subtitle: l.ordersCourierHint,
                onTap: () => _courier(context),
              ),
          ]),
        ),
        gap,
        RqCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Text(l.ordersItems, style: AppTextStyles.bodyStrong),
            for (final OrderItem i in o.items)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Text(isolateText(i.description), style: AppTextStyles.body),
                      Text('${formatNumber(i.quantity)} × ${formatMoney(i.unitPrice, currencyCode: o.currency)}',
                          style: soft),
                    ]),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(formatMoney(i.total, currencyCode: o.currency), style: AppTextStyles.body),
                ]),
              ),
            const Divider(height: AppSpacing.xl),
            Row(children: <Widget>[
              Expanded(child: Text(l.ordersTotal, style: AppTextStyles.bodyStrong)),
              Text(formatMoney(o.total, currencyCode: o.currency), style: AppTextStyles.bodyStrong),
            ]),
          ]),
        ),
        if (o.notes?.trim().isNotEmpty ?? false) ...<Widget>[
          gap,
          RqCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              Text(l.ordersNote, style: AppTextStyles.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Text(isolateText(o.notes!.trim()), style: AppTextStyles.body),
            ]),
          ),
        ],
        if (rights.write && o.status == OrderStatus.ready) ...<Widget>[
          gap,
          RqButton.secondary(
            label: l.ordersDoWay,
            icon: Icons.local_shipping_outlined,
            onPressed: state.busy ? null : () => context.read<OrderDetailCubit>().move(OrderStatus.dispatched),
          ),
        ],
        if (rights.write && o.status.canCancel) ...<Widget>[
          gap,
          RqButton.ghost(label: l.ordersCancel, onPressed: state.busy ? null : () => _cancel(context)),
        ],
      ],
    );
  }
}
