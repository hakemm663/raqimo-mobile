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
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../../domain/entities/live_view.dart';
import '../cubit/live_cubit.dart';
import 'live_text.dart';

/// On Home, for the owner and admins: the places where something waits for a
/// person. It reads again whenever Home does.
class LiveStrip extends StatelessWidget {
  const LiveStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final bool allowed = context.select((WorkspaceCubit c) => switch (c.state) {
          OsLoaded<WorkspaceSnapshot>(:final WorkspaceSnapshot data) => data.access.managesWorkflows,
          _ => false,
        });
    if (!allowed) return const SizedBox.shrink();
    return BlocProvider<LiveCubit>(create: (_) => getIt<LiveCubit>()..load(), child: const LiveStripView());
  }
}

@visibleForTesting
class LiveStripView extends StatelessWidget {
  const LiveStripView({super.key});

  @override
  Widget build(BuildContext context) {
    void again() => unawaited(context.read<LiveCubit>().load(quiet: true));
    return LiveRefresh(
      routes: liveRoutes,
      onNews: again,
      child: BlocListener<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
        listener: (_, __) => again(),
        child: BlocBuilder<LiveCubit, LoadState<LiveData>>(
          builder: (BuildContext context, LoadState<LiveData> s) => switch (s) {
            LoadDone<LiveData>(:final LiveData data) when !data.view.example => _strip(context, data.view, again),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  Widget _strip(BuildContext context, LiveView view, VoidCallback again) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Approvals have their own row on Home.
    final List<LivePlace> need =
        view.busiestFirst.where((LivePlace p) => p.needsYou > 0 && p.place != Place.approval).toList();
    Future<void> open(String path) async {
      await context.push(path);
      if (context.mounted) again();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: RqCard(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          RqListRow(
            leading: const RqIconTile(icon: Icons.sensors_rounded, color: AppColors.brandBlue),
            title: l.liveTitle,
            subtitle: need.isEmpty ? l.liveNeeds(0) : null,
            onTap: () => open('/live'),
          ),
          if (need.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: Row(children: <Widget>[
                for (final LivePlace p in need)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                    child: RqChip(
                      icon: placeLook(l, p.place).icon,
                      label: '${placeLook(l, p.place).name} ${formatNumber(p.needsYou)}',
                      semanticLabel:
                          '${placeLook(l, p.place).name}, ${formatNumber(p.needsYou)} ${placeLook(l, p.place).need}',
                      onTap: () => open(placeLook(l, p.place).path),
                    ),
                  ),
              ]),
            ),
        ]),
      ),
    );
  }
}
