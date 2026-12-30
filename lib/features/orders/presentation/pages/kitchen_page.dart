import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/device/keep_awake.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_error.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/order.dart';
import '../cubit/kitchen_cubit.dart';
import '../widgets/kitchen_ticket.dart';

/// The one screen of the kitchen: new, cooking, ready. It stays open all day,
/// so it looks for new orders by itself and keeps the screen on.
class KitchenPage extends StatelessWidget {
  const KitchenPage({super.key});

  static const String routeName = '/kitchen';

  /// Not every order makes a live event, so it also looks this often.
  static const Duration lookEvery = Duration(seconds: 15);

  @override
  Widget build(BuildContext context) => BlocProvider<KitchenCubit>(
        create: (_) => getIt<KitchenCubit>()..load(),
        child: const KeepAwake(child: _View()),
      );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  static const List<OrderStatus> _groups = <OrderStatus>[
    OrderStatus.confirmed,
    OrderStatus.fulfilling,
    OrderStatus.ready,
  ];

  int _tab = 0;
  Timer? _look;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _start();
    _life = AppLifecycleListener(
      onHide: () {
        _look?.cancel();
        context.read<KitchenCubit>().flush();
      },
      onShow: () {
        _again();
        _start();
      },
    );
  }

  void _start() {
    _look?.cancel();
    _look = Timer.periodic(KitchenPage.lookEvery, (_) => _again());
  }

  void _again() => unawaited(context.read<KitchenCubit>().load(quiet: true));

  @override
  void dispose() {
    _look?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return LiveRefresh(
      routes: const <String>{'orders', 'ops-orders', 'pos'},
      onNews: _again,
      child: Scaffold(
        appBar: RqAppBar(title: l.kitTitle),
        body: SafeArea(
          bottom: false,
          child: BlocConsumer<KitchenCubit, LoadState<KitchenView>>(
            listenWhen: (_, LoadState<KitchenView> s) => s is LoadDone<KitchenView> && s.data.error != null,
            listener: (BuildContext context, LoadState<KitchenView> s) {
              if (s case LoadDone<KitchenView>(data: KitchenView(:final error?))) {
                AppSnackbar.error(context, failureText(l, error));
              }
            },
            builder: (BuildContext context, LoadState<KitchenView> s) => switch (s) {
              LoadBusy<KitchenView>() => ListView(padding: AppSpacing.page, children: const <Widget>[
                  RqSkeleton(height: 190, radius: 20),
                  SizedBox(height: AppSpacing.md),
                  RqSkeleton(height: 190, radius: 20),
                ]),
              LoadFailed<KitchenView>(:final failure) =>
                LoadErrorState(title: l.kitError, failure: failure, onRetry: context.read<KitchenCubit>().load),
              LoadDone<KitchenView>(:final KitchenView data) => _board(l, data),
            },
          ),
        ),
      ),
    );
  }

  Widget _board(AppLocalizations l, KitchenView v) => LayoutBuilder(builder: (_, BoxConstraints box) {
        // Three columns need room for words, also when these are large.
        final bool wide = box.maxWidth >= MediaQuery.textScalerOf(context).scale(16) * 45;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          if (v.lost)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
              child: Text(
                l.kitLost(formatTime(v.checkedAt)),
                style: AppTextStyles.bodyStrong.copyWith(color: AppColors.warning.ink(context)),
              ),
            ),
          if (v.orders.isEmpty)
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: RqEmptyState(icon: Icons.soup_kitchen_outlined, title: l.kitNone, message: l.kitNoneHint),
                ),
              ),
            )
          else if (wide)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                  for (final OrderStatus g in _groups)
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                        _title(l, g, v.at(g).length),
                        Expanded(child: _list(l, v, g, side: AppSpacing.sm)),
                      ]),
                    ),
                ]),
              ),
            )
          else ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
              child: RqTabs(
                tabs: <String>[
                  for (final OrderStatus g in _groups) '${kitchenGroup(l, g).$1} ${formatNumber(v.at(g).length)}',
                ],
                index: _tab,
                scrollable: MediaQuery.textScalerOf(context).scale(10) > 12,
                onChanged: (int i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: RqRefresh(
                onRefresh: () => context.read<KitchenCubit>().load(quiet: true),
                child: _list(l, v, _groups[_tab], side: AppSpacing.lg),
              ),
            ),
          ],
        ]);
      });

  Widget _title(AppLocalizations l, OrderStatus g, int count) {
    final (String title, _, Color color) = kitchenGroup(l, g);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
      child: Semantics(
        header: true,
        child: Row(children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: 6,
              height: 22,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.pill)),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: Text('$title · ${formatNumber(count)}', style: AppTextStyles.title)),
        ]),
      ),
    );
  }

  Widget _list(AppLocalizations l, KitchenView v, OrderStatus g, {required double side}) {
    final List<CommerceOrder> orders = v.at(g);
    final KitchenCubit cubit = context.read<KitchenCubit>();
    final DateTime now = DateTime.now();
    return ListView.separated(
      key: PageStorageKey<OrderStatus>(g),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(side, AppSpacing.md, side, pageBottomPadding(context)),
      itemCount: orders.isEmpty ? 1 : orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, int i) {
        if (orders.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(l.kitEmpty, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          );
        }
        final CommerceOrder o = orders[i];
        return KitchenTicket(
          o,
          key: ValueKey<String>(o.id),
          now: now,
          move: v.moves[o.id],
          onNext: v.canWrite
              ? () {
                  HapticFeedback.mediumImpact();
                  cubit.next(o);
                }
              : null,
          onUndo: () => cubit.undo(o.id),
        );
      },
    );
  }
}
