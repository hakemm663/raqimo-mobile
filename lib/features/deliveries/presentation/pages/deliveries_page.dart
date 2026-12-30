import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/live/live_refresh.dart';
import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/share_origin.dart';
import '../../../../core/widgets/load_error.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/courier_route.dart';
import '../widgets/delivery_close_sheet.dart';
import '../widgets/delivery_map.dart';
import 'new_delivery_page.dart';

/// Deliveries page — dispatcher board (mine:false) or courier road view (mine:true).
class DeliveriesPage extends StatelessWidget {
  const DeliveriesPage({super.key, this.mine = false});
  final bool mine;

  @override
  Widget build(BuildContext context) => BlocProvider<DeliveriesCubit>(
        create: (_) => (getIt<DeliveriesCubit>()..mine = mine)..load(),
        child: _WhileOnScreen(child: _View(mine: mine)),
      );

  @visibleForTesting
  static Widget buildForTest({bool mine = false, required DeliveriesCubit cubit}) =>
      BlocProvider<DeliveriesCubit>.value(value: cubit, child: _WhileOnScreen(child: _View(mine: mine)));
}

/// Location is shared only while the app is on screen.
class _WhileOnScreen extends StatefulWidget {
  const _WhileOnScreen({required this.child});
  final Widget child;

  @override
  State<_WhileOnScreen> createState() => _WhileOnScreenState();
}

class _WhileOnScreenState extends State<_WhileOnScreen> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    final DeliveriesCubit cubit = context.read<DeliveriesCubit>();
    _life = AppLifecycleListener(onHide: cubit.hidden, onShow: cubit.shown);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _View extends StatelessWidget {
  const _View({required this.mine});
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // A main tab for the courier, a pushed page for the owner.
    return Scaffold(
      appBar: mine
          ? RqBrandBar(title: l.deliveriesMineTitle)
          : RqAppBar(title: l.deliveriesPageTitle, actions: const <Widget>[_NewDeliveryAction()]),
      body: LiveRefresh(
        routes: const <String>{'deliveries', 'orders'},
        onNews: () => context.read<DeliveriesCubit>().load(quiet: true),
        child: BlocConsumer<DeliveriesCubit, OsState<List<Delivery>>>(
          listener: (ctx, s) {
            if (s is OsLoaded<List<Delivery>> && s.actionError != null) {
              AppSnackbar.error(ctx, failureText(l, s.actionError!));
            }
          },
          builder: (ctx, s) => switch (s) {
            OsLoading<List<Delivery>>() => const RqSkeletonPage(),
            OsFailed<List<Delivery>>(:final Failure failure) => LoadErrorState(
                title: l.empHomeLoadError, failure: failure, onRetry: () => ctx.read<DeliveriesCubit>().load()),
            OsLoaded<List<Delivery>>(:final List<Delivery> data, :final bool busy) => mine
                ? Column(children: <Widget>[
                    const _StateFilter(),
                    Expanded(child: _CourierBody(data: data, busy: busy)),
                  ])
                : _OwnerBody(data: data, busy: busy),
          },
        ),
      ),
    );
  }
}

/// Shown once the page knows this person may send deliveries.
class _NewDeliveryAction extends StatelessWidget {
  const _NewDeliveryAction();

  @override
  Widget build(BuildContext context) => BlocBuilder<DeliveriesCubit, OsState<List<Delivery>>>(
        builder: (BuildContext ctx, OsState<List<Delivery>> s) {
          final DeliveriesCubit cubit = ctx.read<DeliveriesCubit>();
          if (s is! OsLoaded<List<Delivery>> || !cubit.canDispatch) return const SizedBox.shrink();
          return RqIconChip(
            tooltip: AppLocalizations.of(ctx)!.deliveriesNew,
            onTap: () async {
              final bool? created = await Navigator.of(ctx, rootNavigator: true)
                  .push<bool>(MaterialPageRoute<bool>(builder: (_) => const NewDeliveryPage()));
              if (created == true && !cubit.isClosed) await cubit.load(quiet: true);
            },
            child: const Icon(Icons.add_rounded),
          );
        },
      );
}

// ── Owner / dispatcher view ───────────────────────────────────────────────────

class _OwnerBody extends StatelessWidget {
  const _OwnerBody({required this.data, required this.busy});
  final List<Delivery> data;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DeliveriesCubit cubit = context.read<DeliveriesCubit>();
    // Local filter guards against backend returning the wrong set.
    final List<Delivery> visible = data.where((d) => cubit.active ? d.isOpen : !d.isOpen).toList();

    // Build stop coords for the map (active stops only — by list order, not coords).
    final List<LatLng> mapStops =
        data.where((d) => d.isOpen && d.destLat != null).map((d) => LatLng(d.destLat!, d.destLng!)).toList();
    final List<LatLng> couriers = <LatLng>[
      for (final Delivery d in data)
        if (d.onTheWay && d.lastLat != null && d.lastLng != null) LatLng(d.lastLat!, d.lastLng!),
    ];
    final bool hasMap = cubit.active && (mapStops.isNotEmpty || couriers.isNotEmpty);

    return Column(children: <Widget>[
      const _StateFilter(),
      Expanded(
        child: visible.isEmpty
            ? RqEmptyState(icon: Icons.local_shipping_outlined, title: l.deliveriesEmpty)
            : RqRefresh(
                onRefresh: () async => cubit.load(quiet: true),
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(context)),
                  itemCount: hasMap ? visible.length + 1 : visible.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (ctx, i) {
                    if (hasMap && i == 0) {
                      return DeliveryMap(stops: mapStops, couriers: couriers);
                    }
                    final int idx = hasMap ? i - 1 : i;
                    return _OwnerCard(d: visible[idx], busy: busy);
                  },
                ),
              ),
      ),
    ]);
  }
}

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({required this.d, required this.busy});
  final Delivery d;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DeliveriesCubit cubit = context.read<DeliveriesCubit>();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color fgSub = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final String where = <String?>[d.address, d.city].whereType<String>().where((x) => x.isNotEmpty).join(', ');
    final bool needsCourier = d.courierId == null && d.isOpen;
    final String statusText = needsCourier ? l.deliveriesNoCourier : _statusLabel(d.status, l);
    final RqStatusTone statusTone = needsCourier ? RqStatusTone.warning : _tone(d.status);

    return RqCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      // ── Progress + "..." menu ─────────────────────────────────────────────
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(child: _DeliveryProgress(status: d.status)),
        const SizedBox(width: AppSpacing.sm),
        if (d.isOpen) _ProgressMenu(d: d, busy: busy, cubit: cubit, l: l),
      ]),
      const SizedBox(height: AppSpacing.sm),
      // ── Recipient + status badge ──────────────────────────────────────────
      Row(children: <Widget>[
        Expanded(
            child: Text(
          '${isolateText(d.recipientName ?? l.deliveriesCustomer)}${d.orderNumber != null ? ' · ${d.orderNumber}' : ''}',
          style: const TextStyle(fontWeight: FontWeight.w700),
          overflow: TextOverflow.ellipsis,
        )),
        RqStatusBadge(label: statusText, tone: statusTone),
      ]),
      const SizedBox(height: 2),
      if (where.isNotEmpty)
        Text(
          isolateText(where),
          style: TextStyle(fontSize: 13, color: fgSub),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      // ── Courier line ──────────────────────────────────────────────────────
      if (d.isOpen || d.courierName != null) ...<Widget>[
        const SizedBox(height: 2),
        Row(children: <Widget>[
          Icon(Icons.person_pin_outlined, size: 14, color: d.courierId != null ? fgSub : AppColors.warning),
          const SizedBox(width: 4),
          Expanded(
              child: Text(
            d.courierId != null
                ? isolateText(d.courierName ?? cubit.courierLabel(d.courierId, l.deliveriesCourierAssigned))
                : l.deliveriesNoCourier,
            style: TextStyle(
              fontSize: 12,
              color: d.courierId != null ? fgSub : AppColors.warning.ink(context),
            ),
            overflow: TextOverflow.ellipsis,
          )),
        ]),
        // ── Arrival / ETA line ────────────────────────────────────────────
        if (_arrivalLine(d, l) case final String? line when line != null) ...<Widget>[
          const SizedBox(height: 2),
          Row(children: <Widget>[
            Icon(Icons.schedule_outlined, size: 14, color: fgSub),
            const SizedBox(width: 4),
            Text(line, style: TextStyle(fontSize: 12, color: fgSub)),
          ]),
        ],
      ],
      if (d.isOpen && (d.onTheWay && d.courierSeenAt != null || d.customerPinned)) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        Text(
          <String>[
            if (d.onTheWay && d.courierSeenAt != null) l.deliveriesLastSeen(formatTime(d.courierSeenAt!)),
            if (d.customerPinned) l.deliveriesCustomerPinned,
          ].join(' · '),
          style: TextStyle(fontSize: 12, color: fgSub),
        ),
      ],
      if (d.cashCollected case final double cash) ...<Widget>[
        const SizedBox(height: 2),
        Text(
          l.deliveriesCashTaken(formatMoney(cash, currencyCode: context.read<BusinessContextCubit>().currencyCode)),
          style: TextStyle(fontSize: 12, color: fgSub),
        ),
      ],
      if (d.failureReason != null) ...<Widget>[
        const SizedBox(height: 2),
        Text(d.failureReason!, style: TextStyle(fontSize: 12, color: AppColors.negative.ink(context))),
      ],
      const SizedBox(height: AppSpacing.sm),
      // ── Action row: Call | Directions (equal, side by side) ──────────────
      if (d.recipientPhone != null || where.isNotEmpty || d.destLat != null)
        Row(children: <Widget>[
          if (d.recipientPhone != null)
            Expanded(
                child: RqButton.secondary(
                    label: l.deliveriesCall,
                    icon: Icons.call_outlined,
                    size: RqButtonSize.small,
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: d.recipientPhone)))),
          if (d.recipientPhone != null && (where.isNotEmpty || d.destLat != null)) const SizedBox(width: AppSpacing.sm),
          if (d.destLat != null || where.isNotEmpty)
            Expanded(
                child: RqButton.secondary(
                    label: l.deliveriesDirections,
                    icon: Icons.directions_outlined,
                    size: RqButtonSize.small,
                    onPressed: () => launchUrl(
                        d.destLat != null
                            ? Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${d.destLat},${d.destLng}')
                            : Uri.parse(
                                'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(where)}'),
                        mode: LaunchMode.externalApplication))),
        ]),
      // ── Main owner CTA: Assign / Change courier (full width below) ────────
      if (d.isOpen && cubit.canDispatch) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        // Only a delivery without a courier asks for attention.
        if (d.courierId == null)
          RqButton.primary(
            label: l.deliveriesAssignCourier,
            icon: Icons.person_add_outlined,
            loading: busy,
            onPressed: busy ? null : () => _showAssignCourierSheet(context, cubit, d, l),
          )
        else
          RqButton.secondary(
            label: l.deliveriesChangeCourier,
            icon: Icons.swap_horiz_rounded,
            onPressed: busy ? null : () => _showAssignCourierSheet(context, cubit, d, l),
          ),
      ],
    ]));
  }
}

class _StateFilter extends StatelessWidget {
  const _StateFilter();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DeliveriesCubit cubit = context.read<DeliveriesCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
      child: RqSegmented(
        segments: <String>[l.deliveriesActive, l.deliveriesFinished],
        index: cubit.active ? 0 : 1,
        onChanged: (int i) => cubit.filter(active: i == 0),
      ),
    );
  }
}

/// Three-dot menu: the dispatcher reports progress for the courier and shares
/// the customer's tracking link.
class _ProgressMenu extends StatelessWidget {
  const _ProgressMenu({required this.d, required this.busy, required this.cubit, required this.l});
  final Delivery d;
  final bool busy;
  final DeliveriesCubit cubit;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final List<(String, String)> items = <(String, String)>[
      if (d.trackingUrl != null) ('share', l.deliveriesTrackingLink),
      if (cubit.canDispatch) ...<(String, String)>[
        if (d.status == 'assigned') ('picked_up', l.deliveriesPickedUp),
        if (d.status == 'picked_up') ('in_transit', l.deliveriesOnTheWay),
        if (d.onTheWay) ...<(String, String)>[
          ('delivered', l.deliveriesDelivered),
          ('failed', l.deliveriesCannotDeliver),
        ],
      ],
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, size: 20),
      enabled: !busy,
      onSelected: (String v) => switch (v) {
        'share' => shareText(context, d.trackingUrl!),
        'delivered' || 'failed' => _closeDelivery(context, cubit, d, ok: v == 'delivered'),
        _ => cubit.progress(d.id, v),
      },
      itemBuilder: (_) => <PopupMenuEntry<String>>[
        for (final (String value, String label) in items) PopupMenuItem<String>(value: value, child: Text(label)),
      ],
    );
  }
}

Future<void> _closeDelivery(BuildContext context, DeliveriesCubit cubit, Delivery d, {required bool ok}) async {
  final DeliveryClose? end =
      await showDeliveryCloseSheet(context, ok: ok, currency: context.read<BusinessContextCubit>().currencyCode);
  if (end == null || cubit.isClosed) return;
  await cubit.progress(d.id, ok ? 'delivered' : 'failed', note: end.note.isEmpty ? null : end.note, cash: end.cash);
}

// ── Courier view ──────────────────────────────────────────────────────────────

class _CourierBody extends StatelessWidget {
  const _CourierBody({required this.data, required this.busy});
  final List<Delivery> data;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DeliveriesCubit cubit = context.read<DeliveriesCubit>();
    final List<Delivery> route = courierRoute(data);
    final Delivery? active = route.firstOrNull;
    final List<Delivery> laterStops = route.skip(1).toList();
    final List<Delivery> done = data.where((d) => !d.isOpen).toList();

    final List<LatLng> mapStops = <LatLng>[
      for (final Delivery d in route)
        if (d.destLat != null && d.destLng != null) LatLng(d.destLat!, d.destLng!),
    ];

    return RqRefresh(
      onRefresh: () async => cubit.load(quiet: true),
      child: CustomScrollView(
        slivers: <Widget>[
          if (route.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                child: Text(
                  localDigits(l.deliveriesLeft(route.length)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          // ── Map card (only when at least one stop has coords) ──────────────
          if (mapStops.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                child: DeliveryMap(
                  stops: mapStops,
                  firstIsNext: active?.destLat != null && active?.destLng != null,
                  // Show courier's own dot only while actively on the way —
                  // the widget requests permission via Geolocator before enabling.
                  showMyLocation: active != null && active.onTheWay,
                ),
              ),
            ),
          // ── Next stop card ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              child: active != null
                  ? _NextStopCard(d: active, busy: busy)
                  : RqEmptyState(icon: Icons.check_circle_outline, title: l.deliveriesAllDone),
            ),
          ),
          // ── After that: numbered later stops ──────────────────────────────
          if (laterStops.isNotEmpty) ...<Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.sm),
                child: Text(l.deliveriesAfterThat, style: Theme.of(context).textTheme.titleSmall),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final Delivery d = laterStops[i];
                  final String where =
                      <String?>[d.address, d.city].whereType<String>().where((x) => x.isNotEmpty).join(', ');
                  final bool dark = Theme.of(ctx).brightness == Brightness.dark;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                    child: RqCard(
                        child: Row(children: <Widget>[
                      // Stop number badge (1 = active, so later starts at 2)
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: .12),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          localDigits('${i + 2}'),
                          style:
                              TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.info.ink(context)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                        Text(
                          isolateText(d.recipientName ?? l.deliveriesCustomer),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (where.isNotEmpty)
                          Text(
                            isolateText(where),
                            style: TextStyle(
                              fontSize: 12,
                              color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ])),
                    ])),
                  );
                },
                childCount: laterStops.length,
              ),
            ),
          ],
          // ── Finished deliveries ────────────────────────────────────────────
          if (done.isNotEmpty) ...<Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.sm),
                child: Text(l.deliveriesFinished, style: Theme.of(context).textTheme.titleSmall),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                  child: _CompactCard(d: done[i]),
                ),
                childCount: done.length,
              ),
            ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: pageBottomPadding(context))),
        ],
      ),
    );
  }
}

class _NextStopCard extends StatelessWidget {
  const _NextStopCard({required this.d, required this.busy});
  final Delivery d;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DeliveriesCubit cubit = context.read<DeliveriesCubit>();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color fgSub = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final String where = <String?>[d.address, d.city].whereType<String>().where((x) => x.isNotEmpty).join(', ');
    final Uri? nav = d.destLat != null
        ? Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${d.destLat},${d.destLng}')
        : where.isNotEmpty
            ? Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(where)}')
            : null;

    final String mainLabel = switch (d.status) {
      'assigned' => l.deliveriesPickedUp,
      'picked_up' => l.deliveriesOnTheWay,
      _ => l.deliveriesDelivered,
    };
    final IconData mainIcon = switch (d.status) {
      'assigned' => Icons.inventory_2_outlined,
      'picked_up' => Icons.near_me_outlined,
      _ => Icons.check_circle_outline,
    };

    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(l.deliveriesNextStop,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.info.ink(context), letterSpacing: 0.6)),
        const SizedBox(height: 2),
        Text(
          isolateText(d.recipientName ?? l.deliveriesCustomer),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        if (d.orderNumber != null) ...<Widget>[
          const SizedBox(height: 2),
          Text('# ${d.orderNumber}', style: TextStyle(fontSize: 12, color: fgSub)),
        ],
        if (where.isNotEmpty) ...<Widget>[
          const SizedBox(height: 4),
          Text(isolateText(where), style: TextStyle(fontSize: 13, color: fgSub), maxLines: 2),
        ],
        if (d.onTheWay) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(l.deliveriesLocationNotice, style: TextStyle(fontSize: 11, color: AppColors.info.ink(context))),
        ],
        const SizedBox(height: AppSpacing.lg),
        // ── Call | Directions (equal row, side by side) ───────────────────
        if (nav != null || d.recipientPhone != null)
          Row(children: <Widget>[
            if (d.recipientPhone != null)
              Expanded(
                  child: RqButton.secondary(
                      label: l.deliveriesCall,
                      icon: Icons.call_outlined,
                      onPressed: () => launchUrl(Uri(scheme: 'tel', path: d.recipientPhone)))),
            if (d.recipientPhone != null && nav != null) const SizedBox(width: AppSpacing.sm),
            if (nav != null)
              Expanded(
                  child: RqButton.secondary(
                      label: l.deliveriesDirections,
                      icon: Icons.navigation_outlined,
                      onPressed: () => launchUrl(nav, mode: LaunchMode.externalApplication))),
          ]),
        const SizedBox(height: AppSpacing.sm),
        // ── Full-width primary CTA ────────────────────────────────────────
        RqButton.primary(
          label: mainLabel,
          icon: mainIcon,
          loading: busy,
          onPressed: busy
              ? null
              : () async {
                  if (d.status == 'in_transit') {
                    await _closeDelivery(context, cubit, d, ok: true);
                  } else {
                    await cubit.progress(d.id, d.status == 'assigned' ? 'picked_up' : 'in_transit');
                  }
                },
        ),
        if (d.onTheWay) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          // "Couldn't deliver" — secondary (neutral, not ghost/link).
          RqButton.secondary(
            label: l.deliveriesCannotDeliver,
            icon: Icons.block_outlined,
            onPressed: busy ? null : () => _closeDelivery(context, cubit, d, ok: false),
          ),
        ],
      ]),
    );
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.d});
  final Delivery d;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color fgSub = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final String where = <String?>[d.address, d.city].whereType<String>().where((x) => x.isNotEmpty).join(', ');
    return RqCard(
        child: Row(children: <Widget>[
      Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(isolateText(d.recipientName ?? l.deliveriesCustomer),
            style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
        if (where.isNotEmpty)
          Text(isolateText(where), style: TextStyle(fontSize: 12, color: fgSub), overflow: TextOverflow.ellipsis),
      ])),
      const SizedBox(width: AppSpacing.sm),
      RqStatusBadge(label: _statusLabel(d.status, l), tone: _tone(d.status)),
    ]));
  }
}

// ── Progress bar with step labels ─────────────────────────────────────────────

class _DeliveryProgress extends StatelessWidget {
  const _DeliveryProgress({required this.status});
  final String status;

  int get _step => switch (status) {
        'assigned' => 1,
        'picked_up' => 2,
        'in_transit' => 3,
        'delivered' => 4,
        _ => 0,
      };
  bool get _failed => status == 'failed' || status == 'cancelled';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    const Color done = AppColors.positive;
    final Color active = _failed ? AppColors.negative : AppColors.info;
    final int step = _step;
    final List<String> names = <String>[
      l.deliveriesStepAssigned,
      l.deliveriesPickedUp,
      l.deliveriesOnTheWay,
      l.deliveriesDelivered,
    ];
    final Color muted = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color strong = dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    /// Half of the line on either side of a dot; the outer ends stay empty.
    Widget line({required bool visible, required bool reached}) => Expanded(
          child: Container(
            height: 2,
            color: !visible
                ? Colors.transparent
                : reached && !_failed
                    ? done
                    : border,
          ),
        );

    // Four equal columns, so a long label wraps instead of overflowing.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 1; i <= 4; i++)
          Expanded(
            child: Column(children: <Widget>[
              Row(children: <Widget>[
                line(visible: i > 1, reached: i <= step),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < step ? done : (i == step ? active : border),
                  ),
                ),
                line(visible: i < 4, reached: i < step),
              ]),
              const SizedBox(height: AppSpacing.xs),
              Text(
                names[i - 1],
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: i == step ? strong : muted,
                  fontWeight: i == step ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

// ── Delivery helpers ──────────────────────────────────────────────────────────

/// Returns localised "Arrived" or "About N min" only when the data is fresh; null otherwise.
/// - arrivedAt: only shown on the same calendar day (avoids a week-old "Arrived").
/// - time left: see [Delivery.freshEta].
String? _arrivalLine(Delivery d, AppLocalizations l) {
  final DateTime now = DateTime.now();
  final DateTime? arrived = d.arrivedAt;
  if (arrived != null) {
    final bool sameDay = arrived.year == now.year && arrived.month == now.month && arrived.day == now.day;
    if (sameDay) return l.deliveriesArrived;
  }
  final int? eta = d.freshEta(now);
  if (eta != null) return l.deliveriesEtaMinutes(localDigits('$eta'));
  return null;
}

/// Shows a bottom-sheet team picker so the owner can assign or unassign a courier.
Future<void> _showAssignCourierSheet(
    BuildContext context, DeliveriesCubit cubit, Delivery d, AppLocalizations l) async {
  // Load team members in parallel with opening the sheet.
  final Future<List<TeamMember>> teamFuture =
      getIt<GetTeam>()(const NoParams()).then((r) => r.fold((_) => <TeamMember>[], (t) => t));
  await RqSheet.show<void>(
    context: context,
    title: d.courierId == null ? l.deliveriesAssignCourier : l.deliveriesChangeCourier,
    builder: (ctx) => _AssignCourierSheet(
      currentCourierId: d.courierId,
      deliveryId: d.id,
      teamFuture: teamFuture,
      cubit: cubit,
      l: l,
    ),
  );
}

class _AssignCourierSheet extends StatefulWidget {
  const _AssignCourierSheet({
    required this.currentCourierId,
    required this.deliveryId,
    required this.teamFuture,
    required this.cubit,
    required this.l,
  });
  final String? currentCourierId;
  final String deliveryId;
  final Future<List<TeamMember>> teamFuture;
  final DeliveriesCubit cubit;
  final AppLocalizations l;

  @override
  State<_AssignCourierSheet> createState() => _AssignCourierSheetState();
}

class _AssignCourierSheetState extends State<_AssignCourierSheet> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentCourierId;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<TeamMember>>(
        future: widget.teamFuture,
        builder: (ctx, snap) {
          if (!snap.hasData) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final List<TeamMember> team = snap.data!
              .where((m) =>
                  m.role == WorkRole.courier ||
                  m.role == WorkRole.staff ||
                  m.role == WorkRole.admin ||
                  m.role == WorkRole.owner)
              .toList();
          return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            ...team.map((m) {
              final bool selected = _selected == m.userId;
              return ListTile(
                onTap: () => setState(() => _selected = selected ? null : m.userId),
                leading: CircleAvatar(
                  radius: 18,
                  child: Text((m.name ?? m.email ?? '?').substring(0, 1).toUpperCase()),
                ),
                title: Text(m.name ?? m.email ?? m.userId),
                subtitle: m.jobTitle != null ? Text(m.jobTitle!) : null,
                trailing: selected ? const Icon(Icons.check_circle, color: AppColors.positive) : null,
              );
            }),
            // Remove courier option when one is currently assigned.
            if (widget.currentCourierId != null) ...<Widget>[
              const Divider(),
              ListTile(
                onTap: () => setState(() => _selected = null),
                leading: const Icon(Icons.person_remove_outlined, color: AppColors.negative),
                title: Text(widget.l.deliveriesRemoveCourier, style: TextStyle(color: AppColors.negative.ink(context))),
                trailing: _selected == null ? const Icon(Icons.check_circle, color: AppColors.negative) : null,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(children: <Widget>[
                Expanded(
                    child: RqButton.ghost(label: widget.l.deliveriesBack, onPressed: () => Navigator.pop(context))),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: RqButton.primary(
                        label: widget.l.deliveriesAssignCourier,
                        onPressed: (_selected == widget.currentCourierId)
                            ? null
                            : () async {
                                Navigator.pop(context);
                                await widget.cubit.assignCourier(widget.deliveryId, _selected);
                              })),
              ]),
            ),
          ]);
        },
      );
}

// ── Shared helpers ────────────────────────────────────────────────────────────

RqStatusTone _tone(String status) => switch (status) {
      'delivered' || 'approved' => RqStatusTone.positive,
      'failed' || 'cancelled' => RqStatusTone.danger,
      'pending' || 'assigned' || 'in_transit' || 'picked_up' => RqStatusTone.info,
      _ => RqStatusTone.neutral,
    };

String _statusLabel(String status, AppLocalizations l) => switch (status) {
      'assigned' => l.deliveriesStepAssigned,
      'picked_up' => l.deliveriesPickedUp,
      'in_transit' => l.deliveriesOnTheWay,
      'delivered' => l.deliveriesDelivered,
      'failed' => l.deliveriesCannotDeliver,
      _ => status.replaceAll('_', ' '),
    };
