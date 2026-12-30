import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/live_view.dart';
import '../cubit/live_cubit.dart';
import '../widgets/live_text.dart';

/// The business right now: how much stands at each place, what needs a person,
/// and what moved in the last day.
class LivePage extends StatelessWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<LiveCubit>(
        create: (_) => getIt<LiveCubit>()..load(),
        child: const LivePageView(),
      );
}

@visibleForTesting
class LivePageView extends StatefulWidget {
  const LivePageView({super.key});

  @override
  State<LivePageView> createState() => _LivePageViewState();
}

class _LivePageViewState extends State<LivePageView> {
  late final AppLifecycleListener _life = AppLifecycleListener(onResume: _again);

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _again() => unawaited(context.read<LiveCubit>().load(quiet: true));

  /// Opens a list. What was done there shows when the person comes back.
  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) _again();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.liveTitle),
      body: LiveRefresh(
        routes: liveRoutes,
        onNews: _again,
        child: BlocListener<LiveCubit, LoadState<LiveData>>(
          listener: (BuildContext context, LoadState<LiveData> s) {
            if (s case LoadDone<LiveData>(:final LiveData data) when data.fresh.isNotEmpty) {
              if (RqMotion.enabled(context)) unawaited(HapticFeedback.lightImpact());
            }
          },
          child: LoadBody<LiveCubit, LiveData>(errorTitle: l.liveLoadError, slivers: (LiveData d) => _slivers(l, d)),
        ),
      ),
    );
  }

  List<Widget> _slivers(AppLocalizations l, LiveData d) {
    final LiveView v = d.view;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final TextStyle warn = AppTextStyles.caption.copyWith(color: AppColors.warning.ink(context));
    return <Widget>[
      pageBox(Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        if (v.example) ...<Widget>[
          RqBadge(label: l.liveExample, variant: RqBadgeVariant.warning),
          const SizedBox(height: AppSpacing.sm),
          Text(l.liveExampleBody),
        ] else ...<Widget>[
          Text(localDigits(l.liveNeeds(v.needsYou)), style: AppTextStyles.headline),
          const SizedBox(height: AppSpacing.xs),
          d.old
              ? Text(l.liveOld('${formatDayMonth(v.at)} · ${formatTime(v.at)}'), style: warn)
              : Text(l.liveCheckedAt(formatTime(v.at)), style: small),
        ],
      ])),
      pageBox(
        RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (final (int i, LivePlace p) in v.busiestFirst.indexed) ...<Widget>[
              if (i > 0) const RqRowDivider(startInset: 68),
              _PlaceRow(p, onTap: v.example ? null : () => _open(placeLook(l, p.place).path)),
            ],
          ]),
        ),
        top: AppSpacing.lg,
      ),
      if (!v.example)
        pageBox(
          RqGroup(title: l.liveMoves, children: <Widget>[
            if (v.moves.isEmpty)
              Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.liveMovesEmpty, style: small)),
            for (final LiveMove m in v.moves.take(20))
              RqListRow(
                key: ValueKey<String>(m.id),
                leading: RqIconTile(
                  icon: moveIcon(m.kind),
                  color: m.kind == MoveKind.payment ? AppColors.positive : AppColors.brandBlue,
                ),
                title: isolateText(m.title.of(l.localeName)),
                subtitle: '${placeLook(l, m.to).name} · ${formatTime(m.at)}',
                trailingText: m.amount == null ? null : formatMoney(m.amount!, currencyCode: v.currency),
                trailing: d.fresh.contains(m.id) ? RqBadge(label: l.liveNew, variant: RqBadgeVariant.brand) : null,
                onTap: () => _open(movePath(l, m)),
              ),
          ]),
          top: AppSpacing.xl,
        ),
    ];
  }
}

/// One place: its name, what waits there, and how much is there.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow(this.p, {required this.onTap});
  final LivePlace p;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final look = placeLook(l, p.place);
    final bool needs = p.needsYou > 0;
    final String text = needs
        ? (p.needsYou == p.count ? look.need : l.liveOfAll(formatNumber(p.needsYou), look.need))
        : p.count > 0
            ? look.now
            : l.liveClear;
    return RqListRow(
      semanticLabel: '${look.name}, ${formatNumber(p.count)}, $text',
      leading: RqIconTile(icon: look.icon, color: needs ? AppColors.warning : AppColors.brandBlue),
      title: look.name,
      subtitle: text,
      trailing: Text(
        formatNumber(p.count),
        style: AppTextStyles.headline
            .copyWith(color: needs && p.needsYou == p.count ? AppColors.warning.ink(context) : null),
      ),
      onTap: onTap,
    );
  }
}
