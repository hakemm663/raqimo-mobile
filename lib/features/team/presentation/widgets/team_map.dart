import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/team_location.dart';

/// Marker tones, matching the web: a person who has left is muted (their spot is
/// the last known one, never called current); otherwise green inside the work
/// area, amber outside it.
const String _ok = '#34D399';
const String _warn = '#D97706';
const String _muted = '#9CA3AF';
const String _area = '#1FA6C9';

String _toneOf(TeamMemberLocation p) =>
    p.checkedOut ? _muted : (p.withinGeofence == false ? _warn : _ok);

/// An OpenFreeMap view of the company geofence and a dot per person. Display-only
/// when [interactive] is false (the home card); draggable on the full-screen page.
class TeamMap extends StatefulWidget {
  const TeamMap({
    super.key,
    required this.people,
    required this.geofence,
    this.interactive = false,
    this.height = 190,
    this.myLocation,
    this.onTap,
  });

  final List<TeamMemberLocation> people;
  final CompanyGeofence? geofence;
  final bool interactive;
  final double height;

  /// The device's own position, shown as a blue dot. Read once by the caller
  /// (never here) and passed in; null draws no dot.
  final LatLng? myLocation;

  /// When set, tapping the map reports the tapped point (used to move the pin
  /// on the editor page). Null leaves the map tap-inert.
  final ValueChanged<LatLng>? onTap;

  /// Widget tests cannot create the native map view; set this so the map draws
  /// a neutral placeholder instead of throwing on the platform-view channel.
  @visibleForTesting
  static bool debugDisableMap = false;

  @override
  State<TeamMap> createState() => _TeamMapState();
}

class _TeamMapState extends State<TeamMap> {
  MapLibreMapController? _ctrl;
  bool _styleReady = false;

  static const String _style = 'https://tiles.openfreemap.org/styles/liberty';

  LatLng get _center {
    final CompanyGeofence? g = widget.geofence;
    if (g != null) return LatLng(g.lat, g.lng);
    if (widget.people.isNotEmpty) {
      return LatLng(widget.people.first.lat, widget.people.first.lng);
    }
    return const LatLng(30.0444, 31.2357); // Cairo — only when nothing is set.
  }

  @override
  void didUpdateWidget(TeamMap old) {
    super.didUpdateWidget(old);
    if (_styleReady &&
        (!identical(old.people, widget.people) ||
            old.geofence?.lat != widget.geofence?.lat ||
            old.geofence?.lng != widget.geofence?.lng ||
            old.geofence?.radiusM != widget.geofence?.radiusM ||
            old.myLocation != widget.myLocation)) {
      unawaited(_draw(clear: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (TeamMap.debugDisableMap) return const SizedBox.expand();
    return MapLibreMap(
      styleString: _style,
      initialCameraPosition: CameraPosition(target: _center, zoom: 13.5),
      onMapCreated: (MapLibreMapController c) => _ctrl = c,
      onStyleLoadedCallback: _onStyleLoaded,
      onMapClick: widget.onTap == null
          ? null
          : (math.Point<double> _, LatLng coord) => widget.onTap!(coord),
      attributionButtonPosition: AttributionButtonPosition.bottomRight,
      compassEnabled: false,
      myLocationEnabled: false,
      zoomGesturesEnabled: widget.interactive,
      scrollGesturesEnabled: widget.interactive,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
    );
  }

  Future<void> _onStyleLoaded() {
    _styleReady = true;
    return _draw();
  }

  bool _drawing = false;
  bool _again = false;
  LatLng? _shown; // where the editor's camera last went

  /// One drawing at a time: a change while drawing draws once more at the end,
  /// so two overlapping runs never leave double circles.
  Future<void> _draw({bool clear = false}) async {
    if (_drawing) {
      _again = true;
      return;
    }
    _drawing = true;
    try {
      await _drawOnce(clear: clear);
      while (_again && mounted) {
        _again = false;
        await _drawOnce(clear: true);
      }
    } finally {
      _drawing = false;
    }
  }

  Future<void> _drawOnce({required bool clear}) async {
    final MapLibreMapController? ctrl = _ctrl;
    if (ctrl == null || !mounted) return;
    try {
      if (clear) {
        await ctrl.clearCircles();
        await ctrl.clearFills();
        await ctrl.clearLines();
      }
      final CompanyGeofence? g = widget.geofence;
      if (g != null) {
        await _drawArea(ctrl, g);
        // The workplace pin: a white-ringed teal dot at the centre.
        await ctrl.addCircle(CircleOptions(
          geometry: LatLng(g.lat, g.lng),
          circleRadius: 10,
          circleColor: _area,
          circleStrokeWidth: 3,
          circleStrokeColor: '#FFFFFF',
        ));
      }
      for (final TeamMemberLocation p in widget.people) {
        await ctrl.addCircle(CircleOptions(
          geometry: LatLng(p.lat, p.lng),
          circleRadius: 8,
          circleColor: _toneOf(p),
          circleStrokeWidth: 2,
          circleStrokeColor: '#FFFFFF',
          circleOpacity: p.checkedOut ? 0.55 : 1.0,
        ));
      }
      final LatLng? me = widget.myLocation;
      if (me != null) {
        await ctrl.addCircle(CircleOptions(
          geometry: me,
          circleRadius: 7,
          circleColor: '#2680EB',
          circleStrokeWidth: 3,
          circleStrokeColor: '#FFFFFF',
        ));
      }
      if (mounted) await _fit(ctrl, g);
    } on PlatformException catch (e) {
      if (e.code != 'MAP_DISPOSED') rethrow;
    }
  }

  Future<void> _drawArea(MapLibreMapController ctrl, CompanyGeofence g) async {
    final List<LatLng> ring = _ring(g);
    await ctrl.addFill(FillOptions(
      geometry: <List<LatLng>>[ring],
      fillColor: _area,
      fillOpacity: 0.14,
    ));
    await ctrl.addLine(LineOptions(
      geometry: ring,
      lineColor: _area,
      lineWidth: 2,
      lineOpacity: 0.7,
    ));
  }

  /// A ~48-point polygon approximating the radius in metres around the centre.
  static List<LatLng> _ring(CompanyGeofence g) {
    const int n = 48;
    final double latR = g.radiusM / 111320.0;
    final double lngR = g.radiusM / (111320.0 * math.cos(g.lat * math.pi / 180.0));
    return <LatLng>[
      for (int i = 0; i <= n; i++)
        LatLng(
          g.lat + latR * math.sin(2 * math.pi * i / n),
          g.lng + lngR * math.cos(2 * math.pi * i / n),
        ),
    ];
  }

  Future<void> _fit(MapLibreMapController ctrl, CompanyGeofence? g) async {
    // The editor follows the pin (a found address may be far away) and keeps
    // still while only the radius changes.
    if (widget.onTap != null) {
      if (g == null) return;
      final LatLng pin = LatLng(g.lat, g.lng);
      if (pin == _shown) return;
      await ctrl.animateCamera(
          _shown == null ? CameraUpdate.newLatLngZoom(pin, 15) : CameraUpdate.newLatLng(pin));
      _shown = pin;
      return;
    }
    final List<LatLng> all = <LatLng>[
      for (final TeamMemberLocation p in widget.people) LatLng(p.lat, p.lng),
      if (widget.myLocation != null) widget.myLocation!,
      if (g != null) ..._ring(g),
    ];
    if (all.length < 2) return;
    final double minLat = all.map((LatLng p) => p.latitude).reduce(math.min);
    final double maxLat = all.map((LatLng p) => p.latitude).reduce(math.max);
    final double minLng = all.map((LatLng p) => p.longitude).reduce(math.min);
    final double maxLng = all.map((LatLng p) => p.longitude).reduce(math.max);
    await ctrl.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      ),
      top: 40, bottom: 40, left: 40, right: 40,
    ));
  }
}

/// Full-screen map with the people below it. Opened from the home card.
class TeamMapPage extends StatelessWidget {
  const TeamMapPage({super.key, required this.people, required this.geofence});
  final List<TeamMemberLocation> people;
  final CompanyGeofence? geofence;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return Scaffold(
      appBar: RqAppBar(title: l.teamMapTitle),
      body: Column(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: TeamMap(people: people, geofence: geofence, interactive: true, height: double.infinity),
          ),
          Expanded(
            flex: 2,
            child: people.isEmpty
                ? Center(child: Text(l.teamMapEmpty, style: AppTextStyles.body.copyWith(color: soft)))
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: people.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext ctx, int i) => _PersonRow(person: people[i], soft: soft),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person, required this.soft});
  final TeamMemberLocation person;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String name = (person.name?.isNotEmpty ?? false) ? person.name! : l.teamMemberFallback;
    final Color dot = person.checkedOut
        ? AppColors.darkTextSecondary
        : (person.withinGeofence == false ? AppColors.warning : AppColors.positive);
    final String where = person.checkedOut
        ? l.teamLeftTime(formatTime(person.clockOutAt!))
        : (person.withinGeofence == false ? l.teamMapOutside : l.teamMapInside);
    return RqCard(
      child: Row(children: <Widget>[
        Container(width: 12, height: 12, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(isolateText(name), style: AppTextStyles.bodyStrong),
            Text(where, style: AppTextStyles.caption.copyWith(color: soft)),
          ]),
        ),
        Text(l.teamSinceTime(formatTime(person.clockInAt)),
            style: AppTextStyles.caption.copyWith(color: soft)),
      ]),
    );
  }
}
