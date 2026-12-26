import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/team_location.dart';
import '../cubit/workplace_cubit.dart';
import 'team_map.dart';

/// The workplace map the owner misses on Attendance: the company location, its
/// allowed area, and (for managers) the live team. Self-contained — it builds
/// its own cubit, so the host only drops `const WorkplaceMapCard()` on a page.
class WorkplaceMapCard extends StatelessWidget {
  const WorkplaceMapCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<WorkplaceCubit>(
        create: (_) => getIt<WorkplaceCubit>()..load(),
        child: const _WorkplaceCardView(),
      );

  @visibleForTesting
  static Widget buildForTest({required WorkplaceCubit cubit}) =>
      BlocProvider<WorkplaceCubit>.value(value: cubit, child: const _WorkplaceCardView());
}

class _WorkplaceCardView extends StatelessWidget {
  const _WorkplaceCardView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<WorkplaceCubit, WorkplaceState>(
      builder: (BuildContext ctx, WorkplaceState s) => switch (s) {
        WorkplaceLoading() => const RqSkeleton(height: 240, radius: AppRadius.card),
        WorkplaceReady() when s.offline => _Message(
            text: l.teamWorkplaceOffline,
            onRetry: () => ctx.read<WorkplaceCubit>().load(),
          ),
        WorkplaceReady(workplace: null, isManager: false) => const SizedBox.shrink(),
        WorkplaceReady(workplace: null) => _SetPrompt(),
        WorkplaceReady(:final CompanyGeofence workplace?) => _Loaded(state: s, workplace: workplace),
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.onRetry});
  final String text;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.teamWorkplaceMapTitle, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.xs),
        Text(text, style: AppTextStyles.caption.copyWith(color: _soft(context))),
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RqButton.ghost(label: l.retry, expand: false, onPressed: onRetry),
        ),
      ]),
    );
  }
}

class _SetPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          const RqIconTile(icon: Icons.location_on_rounded, color: AppColors.info),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(l.teamWorkplaceMapTitle, style: AppTextStyles.bodyStrong)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(l.teamSetWorkplaceBody, style: AppTextStyles.caption.copyWith(color: _soft(context))),
        const SizedBox(height: AppSpacing.md),
        RqButton.secondary(
          label: l.teamSetTheWorkplace,
          icon: Icons.add_location_alt_rounded,
          onPressed: () => _editWorkplace(context),
        ),
      ]),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state, required this.workplace});
  final WorkplaceReady state;
  final CompanyGeofence workplace;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color soft = _soft(context);
    final LatLng? me = state.myLocation == null ? null : LatLng(state.myLocation!.lat, state.myLocation!.lng);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.teamWorkplaceMapTitle, style: AppTextStyles.title),
      const SizedBox(height: AppSpacing.md),
      RepaintBoundary(
        child: RqMapCard(
          height: 200,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(builder: (_) => TeamMapPage(people: state.people, geofence: workplace)),
          ),
          footer: Row(children: <Widget>[
            Expanded(child: Text(l.teamWorkplaceLegend, style: AppTextStyles.caption.copyWith(color: soft))),
            Icon(Icons.open_in_full_rounded, size: 18, color: soft),
          ]),
          child: TeamMap(people: state.people, geofence: workplace, myLocation: me),
        ),
      ),
      if (state.distanceM case final double d) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Text(
          l.teamYouAreFrom(_formatDistance(l, d), l.teamRadiusMeters(workplace.radiusM)),
          style: AppTextStyles.caption.copyWith(
            color: d <= workplace.radiusM ? AppColors.positive.ink(context) : AppColors.warning.ink(context),
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      RqButton.secondary(
        label: l.teamWhereAmI,
        icon: Icons.my_location_rounded,
        onPressed: () => _whereAmI(context),
      ),
      if (state.isManager) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.ghost(
          label: l.teamChangeWorkplace,
          icon: Icons.edit_location_alt_outlined,
          onPressed: () => _editWorkplace(context),
        ),
      ],
    ]);
  }

  Future<void> _whereAmI(BuildContext context) async {
    final WorkplaceCubit cubit = context.read<WorkplaceCubit>();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final WhereAmIResult r = await cubit.whereAmI();
    if (!context.mounted || r.located) return;
    AppSnackbar.error(context, l.teamLocationUnavailable);
  }
}

/// Opens the editor, then shows what is saved now.
Future<void> _editWorkplace(BuildContext context) async {
  final WorkplaceCubit cubit = context.read<WorkplaceCubit>();
  await context.push('/attendance/workplace');
  if (!cubit.isClosed) await cubit.load();
}

/// "320 m" under a kilometre, "12 km" above.
String _formatDistance(AppLocalizations l, double meters) {
  if (meters < 1000) return l.teamRadiusMeters(meters.round());
  final double km = meters / 1000;
  return l.teamDistanceKm(km >= 10 ? km.round().toString() : km.toStringAsFixed(1));
}

Color _soft(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
