import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../../../../core/theme/app_spacing.dart';

/// An OpenFreeMap map showing delivery stop markers and optionally the
/// courier's current position.
///
/// Rules:
/// - Only rendered when [stops] is non-empty.
/// - Customer names and addresses are NEVER sent to the tile server; only
///   tile coordinates derived from lat/lng are requested.
/// - There is no routing service: no route line, no km, no ETA.
/// - Location permission is "while in use" only; never background.
class DeliveryMap extends StatefulWidget {
  const DeliveryMap({
    super.key,
    required this.stops,
    this.couriers = const <LatLng>[],
    this.showMyLocation = false,
    this.firstIsNext = true,
  });

  /// Destination coordinates for delivery stops.
  final List<LatLng> stops;

  /// Whether the first of [stops] is the next stop and stands out. False when
  /// the next stop has no position, so another one is never mistaken for it.
  final bool firstIsNext;

  /// Last known position of each courier on the road (owner view only), in
  /// amber so the dispatcher sees where they are now.
  final List<LatLng> couriers;

  /// Whether to show the device's own position dot on the map. The widget
  /// checks Geolocator permission before enabling this — if denied the map
  /// still renders without the dot.
  final bool showMyLocation;

  @override
  State<DeliveryMap> createState() => _DeliveryMapState();
}

class _DeliveryMapState extends State<DeliveryMap> {
  MapLibreMapController? _ctrl;
  bool _locationGranted = false;
  bool _styleReady = false;

  // OpenFreeMap "liberty" style — no dedicated dark variant available.
  static const String _style = 'https://tiles.openfreemap.org/styles/liberty';

  @override
  void initState() {
    super.initState();
    if (widget.showMyLocation) _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return;
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return;
    if (mounted) setState(() => _locationGranted = true);
  }

  @override
  void didUpdateWidget(DeliveryMap old) {
    super.didUpdateWidget(old);
    // Re-draw markers whenever the stop list or courier position changes.
    if (!listEquals(old.stops, widget.stops) ||
        !listEquals(old.couriers, widget.couriers) ||
        old.firstIsNext != widget.firstIsNext) {
      if (_styleReady) unawaited(_draw(clear: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stops.isEmpty && widget.couriers.isEmpty) return const SizedBox.shrink();
    final LatLng center = widget.stops.firstOrNull ?? widget.couriers.first;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: 200,
        child: MapLibreMap(
          styleString: _style,
          initialCameraPosition: CameraPosition(target: center, zoom: 13.5),
          onMapCreated: _onCreated,
          onStyleLoadedCallback: _onStyleLoaded,
          myLocationEnabled: widget.showMyLocation && _locationGranted,
          myLocationTrackingMode: MyLocationTrackingMode.none,
          // The map asserts when compass is asked for without a location.
          myLocationRenderMode:
              widget.showMyLocation && _locationGranted ? MyLocationRenderMode.compass : MyLocationRenderMode.normal,
          // Attribution required by the OpenStreetMap tile license.
          attributionButtonPosition: AttributionButtonPosition.bottomRight,
          compassEnabled: false,
          // Display-only card — no touch gestures.
          zoomGesturesEnabled: false,
          scrollGesturesEnabled: false,
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,
        ),
      ),
    );
  }

  void _onCreated(MapLibreMapController ctrl) {
    _ctrl = ctrl;
    // Do NOT call ctrl.dispose() ourselves; MapLibreMap manages its own
    // controller lifecycle and disposes it when the widget is removed.
  }

  Future<void> _onStyleLoaded() {
    _styleReady = true;
    return _draw();
  }

  /// Draws the markers and fits them on screen. Leaving the page while this
  /// runs closes the map under it; that is not an error.
  Future<void> _draw({bool clear = false}) async {
    try {
      if (clear) await _ctrl?.clearCircles();
      await _addMarkers();
      if (mounted) await _fitBounds();
    } on PlatformException catch (e) {
      if (e.code != 'MAP_DISPOSED') rethrow;
    }
  }

  Future<void> _addMarkers() async {
    final MapLibreMapController? ctrl = _ctrl;
    if (ctrl == null || !mounted) return;
    // Delivery stops: first (next stop) is larger + brighter.
    for (int i = 0; i < widget.stops.length; i++) {
      final bool isNext = widget.firstIsNext && i == 0;
      await ctrl.addCircle(CircleOptions(
        geometry: widget.stops[i],
        circleRadius: isNext ? 11 : 7,
        circleColor: isNext ? '#1565C0' : '#5C8FB8',
        circleStrokeWidth: isNext ? 3 : 2,
        circleStrokeColor: '#FFFFFF',
        circleOpacity: isNext ? 1.0 : 0.75,
      ));
    }
    for (final LatLng courier in widget.couriers) {
      await ctrl.addCircle(CircleOptions(
        geometry: courier,
        circleRadius: 10,
        circleColor: '#F59E0B',
        circleStrokeWidth: 2.5,
        circleStrokeColor: '#FFFFFF',
        circleOpacity: 0.9,
      ));
    }
  }

  Future<void> _fitBounds() async {
    final MapLibreMapController? ctrl = _ctrl;
    if (ctrl == null) return;
    final List<LatLng> all = <LatLng>[
      ...widget.stops,
      ...widget.couriers,
    ];
    if (all.length < 2) return;
    final double minLat = all.map((s) => s.latitude).reduce((a, b) => a < b ? a : b);
    final double maxLat = all.map((s) => s.latitude).reduce((a, b) => a > b ? a : b);
    final double minLng = all.map((s) => s.longitude).reduce((a, b) => a < b ? a : b);
    final double maxLng = all.map((s) => s.longitude).reduce((a, b) => a > b ? a : b);
    await ctrl.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        top: 48,
        bottom: 48,
        left: 32,
        right: 32,
      ),
    );
  }

  @override
  void dispose() {
    // The MapLibreMap widget disposes its own controller when it unmounts.
    // Calling _ctrl?.dispose() here would double-dispose and cause a crash.
    super.dispose();
  }
}
