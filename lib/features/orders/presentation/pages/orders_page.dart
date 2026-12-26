import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../widgets/order_labels.dart';
import '../widgets/order_progress.dart';

/// What the team must prepare, oldest first, each one tap from its next step.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OrdersCubit>(
        create: (_) => getIt<OrdersCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'orders', 'deliveries'},
            onNews: () => ctx.read<OrdersCubit>().load(quiet: true),
            child: const _View(),
          ),
        ),
      );

  @visibleForTesting
  static Widget buildForTest(OrdersCubit cubit) => BlocProvider<OrdersCubit>.value(value: cubit, child: const _View());
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(String path) async {
    final OrdersCubit cubit = context.read<OrdersCubit>();
    await context.push(path);
    if (!cubit.isClosed) await cubit.load(quiet: true);
  }

  static String _label(AppLocalizations l, OrdersView v) => switch (v) {
        OrdersView.toPrepare => l.ordersViewPrepare,
        OrdersView.onTheWay => l.ordersViewWay,
        OrdersView.drafts => l.ordersViewDrafts,
        OrdersView.delivered => l.ordersViewDelivered,
        OrdersView.cancelled => l.ordersViewCancelled,
        OrdersView.all => l.ordersViewAll,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final OrdersCubit cubit = context.read<OrdersCubit>();
    return Scaffold(
      appBar: RqAppBar(
        title: l.ordersTitle,
        actions: <Widget>[
          BlocSelector<OrdersCubit, OrdersState, bool>(
            selector: (OrdersState s) => s is OrdersLoaded && s.canWrite,
            builder: (_, bool canWrite) => canWrite
                ? RqIconChip(
                    tooltip: l.ordersNew, onTap: () => _open('/orders/new'), child: const Icon(Icons.add_rounded))
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: BlocConsumer<OrdersCubit, OrdersState>(
        listenWhen: (_, OrdersState s) => s is OrdersLoaded && s.error != null,
        listener: (BuildContext ctx, OrdersState s) {
          if (s case OrdersLoaded(:final error?)) AppSnackbar.error(ctx, failureText(l, error));
        },
        builder: (BuildContext ctx, OrdersState s) => RqRefresh(
          onRefresh: () => cubit.load(quiet: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                sliver: SliverToBoxAdapter(
                  child: RqSearchField(
                    controller: _search,
                    hint: l.ordersSearch,
                    onSubmitted: cubit.search,
                    onClear: () {
                      _search.clear();
                      cubit.search('');
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(children: <Widget>[
                    for (final OrdersView v in OrdersView.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                        child: RqChip(
                          label: v == cubit.view &&
                                  cubit.query.isEmpty &&
                                  s is OrdersLoaded &&
                                  !v.isPaged &&
                                  s.orders.isNotEmpty
                              ? '${_label(l, v)} · ${formatNumber(s.orders.length)}'
                              : _label(l, v),
                          selected: v == cubit.view && cubit.query.isEmpty,
                          onTap: () {
                            _search.clear();
                            cubit.show(v);
                          },
                        ),
                      ),
                  ]),
                ),
              ),
              ..._content(l, cubit, s),
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l, OrdersCubit cubit, OrdersState s) {
    const EdgeInsets side = EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0);
    switch (s) {
      case OrdersLoading():
        return <Widget>[
          SliverPadding(
            padding: side,
            sliver: SliverList.separated(
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, __) => const RqSkeleton(height: 132, radius: 20),
            ),
          ),
        ];
      case OrdersFailed(:final failure):
        return <Widget>[
          SliverFillRemaining(
            hasScrollBody: false,
            child: RqErrorState(
                title: l.ordersLoadError, message: failureText(l, failure), retryLabel: l.retry, onRetry: cubit.load),
          ),
        ];
      case OrdersLoaded(orders: []):
        return <Widget>[
          SliverFillRemaining(
            hasScrollBody: false,
            child: RqEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: cubit.query.isNotEmpty
                  ? l.noResultsForQuery(cubit.query)
                  : cubit.view == OrdersView.toPrepare
                      ? l.ordersEmptyPrepare
                      : l.ordersEmpty,
              message: cubit.query.isEmpty ? l.ordersEmptyBody : null,
              actionLabel: s.canWrite && cubit.query.isEmpty ? l.ordersNew : null,
              onAction: s.canWrite && cubit.query.isEmpty ? () => _open('/orders/new') : null,
            ),
          ),
        ];
      case OrdersLoaded():
        return <Widget>[
          SliverPadding(
            padding: side,
            sliver: SliverList.separated(
              itemCount: s.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, int i) => _OrderCard(
                key: ValueKey<String>(s.orders[i].id),
                order: s.orders[i],
                canWrite: s.canWrite,
                busy: s.busyId == s.orders[i].id,
                onOpen: () => _open('/orders/${s.orders[i].id}'),
              ),
            ),
          ),
          if (s.hasMore)
            SliverPadding(
              padding: side,
              sliver: SliverToBoxAdapter(child: RqButton.ghost(label: l.ordersOlder, onPressed: cubit.loadOlder)),
            ),
        ];
    }
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.canWrite, required this.busy, required this.onOpen, super.key});
  final CommerceOrder order;
  final bool canWrite;
  final bool busy;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CommerceOrder o = order;
    final TextStyle soft = AppTextStyles.caption.copyWith(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary);
    final OrderStatus? next = o.status.next;
    final DateTime now = DateTime.now();
    final bool today = DateUtils.isSameDay(o.createdAt, now);
    return RqCard(
      onTap: onOpen,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Text(isolateText(o.customerName ?? l.ordersNoCustomer),
                style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(formatMoney(o.total, currencyCode: o.currency), style: AppTextStyles.bodyStrong),
        ]),
        const SizedBox(height: AppSpacing.xs),
        Text(
          <String>[
            isolateText(o.orderNumber),
            orderChannel(l, o.channel).$1,
            today ? formatTime(o.createdAt) : formatDayMonth(o.createdAt),
          ].join(' · '),
          style: soft,
        ),
        if (o.items.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          for (final OrderItem i in o.items.take(3))
            Text(orderLine(i), style: AppTextStyles.body, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (o.items.length > 3) Text(l.ordersMoreItems(formatNumber(o.items.length - 3)), style: soft),
        ],
        const SizedBox(height: AppSpacing.md),
        if (o.status != OrderStatus.draft && o.status != OrderStatus.cancelled) ...<Widget>[
          OrderProgress(status: o.status),
          const SizedBox(height: AppSpacing.md),
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            RqStatusBadge(label: orderStatusLabel(l, o.status), tone: orderStatusTone(o.status)),
            if (canWrite && next != null)
              RqButton(
                label: orderMove(l, next).$1,
                variant: RqButtonVariant.secondary,
                size: RqButtonSize.small,
                expand: false,
                loading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        final OrdersCubit cubit = context.read<OrdersCubit>();
                        if (await confirmMove(context, next)) await cubit.move(o, next);
                      },
              ),
          ],
        ),
      ]),
    );
  }
}
