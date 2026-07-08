import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/debug/demo_session.dart';
import '../core/utils/geo_utils.dart';
import '../services/alert_service.dart';
import '../services/location_service.dart';
import 'deployment_provider.dart';
import 'officer_provider.dart';

final isTrackingActiveProvider = StateProvider<bool>((ref) => false);
final currentPositionProvider = StateProvider<Position?>((ref) => null);
final zoneComplianceProvider = StateProvider<bool?>((ref) => null);

/// Recent trail for the polyline. Demo-mode short-circuit — DELETE that
/// block along with core/debug/ once real Supabase access is back.
final recentTrailProvider = FutureProvider<List<GeoPoint>>((ref) async {
  if (ref.watch(isDemoModeProvider)) {
    return demoTrail;
  }
  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  if (officer == null) return [];
  final rows = await LocationService.fetchRecentTrail(officer.id);
  return rows
      .map((r) => GeoPoint(
            (r['latitude'] as num).toDouble(),
            (r['longitude'] as num).toDouble(),
          ))
      .toList();
});

class LocationTrackingController {
  LocationTrackingController(this._ref);
  final Ref _ref;
  StreamSubscription<Position>? _subscription;
  bool _lastCompliant = true;

  Future<void> start() async {
    final officer = _ref.read(currentOfficerProvider).valueOrNull;
    if (officer == null) return;

    final granted = await LocationService.ensurePermission();
    if (!granted) return;

    await _subscription?.cancel();
    _ref.read(isTrackingActiveProvider.notifier).state = true;

    _subscription = LocationService.positionStream().listen((position) async {
      _ref.read(currentPositionProvider.notifier).state = position;

      final deployment = _ref.read(currentDeploymentProvider).valueOrNull;
      bool compliant = true;
      if (deployment != null) {
        compliant = LocationService.checkZoneCompliance(
          zoneType: deployment.zoneType.name,
          lat: position.latitude,
          lng: position.longitude,
          centerLat: deployment.centerLat,
          centerLng: deployment.centerLng,
          radiusMeters: deployment.radiusMeters,
          polygon: deployment.polygonCoordinates,
        );
      }
      _ref.read(zoneComplianceProvider.notifier).state = compliant;

      // Demo-mode: skip real Supabase writes — DELETE this guard along
      // with core/debug/ once real Supabase access is back.
      final demoMode = _ref.read(isDemoModeProvider);
      if (!demoMode) {
        await LocationService.recordTick(
          officerId: officer.id,
          unitId: officer.currentUnitId,
          position: position,
          zoneCompliant: compliant,
        );

        if (_lastCompliant && !compliant) {
          await AlertService.raiseGeofenceBreach(
            officerId: officer.id,
            latitude: position.latitude,
            longitude: position.longitude,
          );
        }
      }
      _lastCompliant = compliant;
    });
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _ref.read(isTrackingActiveProvider.notifier).state = false;
    _ref.read(currentPositionProvider.notifier).state = null;
    _ref.read(zoneComplianceProvider.notifier).state = null;
  }
}

final locationTrackingControllerProvider =
    Provider<LocationTrackingController>((ref) {
  final controller = LocationTrackingController(ref);
  ref.onDispose(() => controller.stop());
  return controller;
});