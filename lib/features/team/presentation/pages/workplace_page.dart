import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/address_result.dart';
import '../../domain/entities/team_location.dart';
import '../cubit/workplace_cubit.dart';
import '../widgets/team_map.dart';

/// Manager-only editor for the workplace centre and radius (route
/// /attendance/workplace). Tap the map or an address to move the pin; the radius
/// slider sets how far around counts as on site. Saving changes who can clock in.
class WorkplacePage extends StatelessWidget {
  const WorkplacePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<WorkplaceCubit>(
        create: (_) => getIt<WorkplaceCubit>()..load(),
        child: const _WorkplaceEditor(),
      );

  @visibleForTesting
  static Widget buildForTest({required WorkplaceCubit cubit}) =>
      BlocProvider<WorkplaceCubit>.value(value: cubit, child: const _WorkplaceEditor());
}

class _WorkplaceEditor extends StatefulWidget {
  const _WorkplaceEditor();
  @override
  State<_WorkplaceEditor> createState() => _WorkplaceEditorState();
}

class _WorkplaceEditorState extends State<_WorkplaceEditor> {
  final TextEditingController _search = TextEditingController();
  LatLng? _center;
  int _radius = 100;
  bool _ready = false;
  bool _busy = false;
  List<AddressResult> _results = const <AddressResult>[];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _seed(WorkplaceReady s) {
    if (_ready) return;
    _ready = true;
    final CompanyGeofence? g = s.workplace;
    if (g == null) return; // nothing is placed until the manager places it
    _center = LatLng(g.lat, g.lng);
    _radius = g.radiusM.clamp(30, 1000);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.teamWorkplaceLabel),
      body: BlocBuilder<WorkplaceCubit, WorkplaceState>(
        builder: (BuildContext ctx, WorkplaceState s) {
          if (s is! WorkplaceReady) {
            return const Center(child: RqSkeleton(height: 120, radius: AppRadius.card));
          }
          // Without the real workplace, saving would move it: ask again instead.
          if (s.offline && !_ready) {
            return RqErrorState(
              title: l.teamWorkplaceOffline,
              retryLabel: l.retry,
              onRetry: () => ctx.read<WorkplaceCubit>().load(),
            );
          }
          _seed(s);
          final LatLng? center = _center;
          final CompanyGeofence? draft =
              center == null ? null : CompanyGeofence(lat: center.latitude, lng: center.longitude, radiusM: _radius);
          return Column(children: <Widget>[
            Expanded(
              child: Stack(children: <Widget>[
                TeamMap(
                  people: const <TeamMemberLocation>[],
                  geofence: draft,
                  interactive: true,
                  height: double.infinity,
                  onTap: (LatLng p) => setState(() => _center = p),
                ),
                PositionedDirectional(
                  top: AppSpacing.md,
                  start: AppSpacing.md,
                  end: AppSpacing.md,
                  child: _SearchBox(
                    controller: _search,
                    results: _results,
                    onSubmitted: _runSearch,
                    onClear: () => setState(() => _results = const <AddressResult>[]),
                    onPick: (AddressResult a) => setState(() {
                      _center = LatLng(a.lat, a.lng);
                      _results = const <AddressResult>[];
                      _search.text = a.label;
                      FocusScope.of(context).unfocus();
                    }),
                  ),
                ),
              ]),
            ),
            _Controls(
              radius: _radius,
              busy: _busy,
              onRadius: (int r) => setState(() => _radius = r),
              onUseLocation: () => _useLocation(ctx),
              placed: center != null,
              onSave: center == null ? null : () => _save(ctx, center),
            ),
          ]);
        },
      ),
    );
  }

  /// Only when the person asks: the address service forbids search as you type.
  Future<void> _runSearch(String q) async {
    if (q.trim().isEmpty) return;
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Either<Failure, List<AddressResult>> r = await context.read<WorkplaceCubit>().searchAddress(q);
    if (!mounted) return;
    r.fold(
      (Failure f) => AppSnackbar.error(context, failureText(l, f)),
      (List<AddressResult> found) {
        if (found.isEmpty) AppSnackbar.info(context, l.teamWorkplaceSearchNone);
        setState(() => _results = found);
      },
    );
  }

  Future<void> _useLocation(BuildContext context) async {
    final WorkplaceCubit cubit = context.read<WorkplaceCubit>();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final GeoPoint? at = await cubit.currentPosition();
    if (!context.mounted) return;
    if (at == null) {
      AppSnackbar.error(context, l.teamLocationUnavailable);
    } else {
      setState(() => _center = LatLng(at.lat, at.lng));
    }
  }

  Future<void> _save(BuildContext context, LatLng center) async {
    final WorkplaceCubit cubit = context.read<WorkplaceCubit>();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? go = await RqDialog.confirm(
      context: context,
      title: l.teamWorkplaceLabel,
      message: l.teamWorkplaceSaveConfirm,
      confirmLabel: l.save,
    );
    if (go != true || !context.mounted) return;
    setState(() => _busy = true);
    final bool ok = await cubit.save(lat: center.latitude, lng: center.longitude, radiusM: _radius);
    if (!context.mounted) return;
    setState(() => _busy = false);
    if (ok) {
      AppSnackbar.success(context, l.teamWorkplaceSaved);
      Navigator.of(context).pop();
    } else {
      AppSnackbar.error(context, l.teamWorkplaceSaveFailed);
    }
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox(
      {required this.controller,
      required this.results,
      required this.onSubmitted,
      required this.onClear,
      required this.onPick});
  final TextEditingController controller;
  final List<AddressResult> results;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final ValueChanged<AddressResult> onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqSearchField(controller: controller, hint: l.teamAddressSearch, onSubmitted: onSubmitted, onClear: onClear),
      if (results.isNotEmpty) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        RqCard(
          padding: EdgeInsets.zero,
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            for (int i = 0; i < results.length; i++) ...<Widget>[
              if (i > 0) const RqRowDivider(),
              RqListRow(
                leading: const Icon(Icons.place_outlined, size: 20),
                title: isolateText(results[i].label),
                showChevron: false,
                onTap: () => onPick(results[i]),
              ),
            ],
          ]),
        ),
      ],
    ]);
  }
}

class _Controls extends StatelessWidget {
  const _Controls(
      {required this.radius,
      required this.busy,
      required this.onRadius,
      required this.onUseLocation,
      required this.onSave,
      required this.placed});
  final int radius;
  final bool busy;
  final ValueChanged<int> onRadius;
  final VoidCallback onUseLocation;
  final VoidCallback? onSave;
  final bool placed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return Container(
      // The map keeps its place when large text makes the controls tall.
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(top: BorderSide(color: dark ? AppColors.darkBorder : AppColors.lightBorder)),
      ),
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(context)),
        child:
            Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Text(placed ? l.teamWorkplaceMoveHint : l.teamWorkplacePickFirst,
              style: AppTextStyles.caption.copyWith(color: soft)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                Text(l.teamRadius, style: AppTextStyles.bodyStrong),
                Text(l.teamRadiusMeters(radius),
                    style: AppTextStyles.bodyStrong.copyWith(color: AppColors.info.ink(context))),
              ]),
          Slider(
            value: radius.toDouble(),
            min: 30,
            max: 1000,
            divisions: 97,
            label: l.teamRadiusMeters(radius),
            activeColor: AppColors.info,
            onChanged: busy ? null : (double v) => onRadius((v / 10).round() * 10),
          ),
          const SizedBox(height: AppSpacing.sm),
          RqButton.secondary(
            label: l.teamUseMyLocation,
            icon: Icons.my_location_rounded,
            onPressed: busy ? null : onUseLocation,
          ),
          const SizedBox(height: AppSpacing.sm),
          RqButton.primary(label: l.save, loading: busy, onPressed: busy ? null : onSave),
        ]),
      ),
    );
  }
}
