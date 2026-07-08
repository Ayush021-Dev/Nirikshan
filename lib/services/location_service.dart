import 'package:geolocator/geolocator.dart';

import '../core/supabase/supabase_client.dart';
import '../core/utils/geo_utils.dart';
import 'battery_service.dart';

/// The most coupled service in this layer — combines device GPS
/// (geolocator), device battery (battery_service), and the geofence
/// math (geo_utils) into a single "record a location tick" operation
/// that writes both required destinations per the PRD:
///   (a) upsert lat/lng/speed/battery/zone_compliant/last_seen onto
///       the officer's own `officers` row
///   (b) insert a new row into `location_updates` for trail history
/// These two writes are combined into one call site (recordTick) so
/// callers (location_provider) can't accidentally do one without the
/// other and drift the two tables out of sync.
class LocationService {
  LocationService._();

  /// Position stream configuration: 10m distance filter keeps writes
  /// from firing on GPS jitter while stationary, without needing a
  /// separate timer. Adjust if the demo needs denser trail points.
  static Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  static Future<bool> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return false;
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Zone compliance for the current position against the officer's
  /// active deployment. Deployment-shape params are passed in rather
  /// than this service fetching the deployment itself, since that
  /// fetch/caching is deployment_provider's job — this stays a pure
  /// combine-and-check step.
  static bool checkZoneCompliance({
    required String zoneType,
    required double lat,
    required double lng,
    double? centerLat,
    double? centerLng,
    double? radiusMeters,
    List<GeoPoint>? polygon,
  }) {
    return GeoUtils.isWithinZone(
      zoneType: zoneType,
      pointLat: lat,
      pointLng: lng,
      centerLat: centerLat,
      centerLng: centerLng,
      radiusMeters: radiusMeters,
      polygon: polygon,
    );
  }

  /// One combined tick: reads current battery, upserts the officer's
  /// own row, and inserts a location_updates history row. zoneCompliant
  /// is precomputed by the caller (via checkZoneCompliance) since it
  /// needs deployment context this service doesn't hold.
  static Future<void> recordTick({
    required String officerId,
    String? unitId,
    required Position position,
    required bool zoneCompliant,
  }) async {
    final battery = await BatteryService.currentLevel();
    final now = DateTime.now().toIso8601String();

    await supabase.from('officers').update({
      'latitude': position.latitude,
      'longitude': position.longitude,
      'speed_kph': position.speed * 3.6, // geolocator gives m/s
      'battery_level': battery,
      'zone_compliant': zoneCompliant,
      'last_seen': now,
    }).eq('id', officerId);

    await supabase.from('location_updates').insert({
      'officer_id': officerId,
      'unit_id': unitId,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'speed_kph': position.speed * 3.6,
      'battery_level': battery,
      'zone_compliant': zoneCompliant,
    });
  }

  /// Recent trail for the tracking screen's polyline — the officer's
  /// own history only (RLS-enforced), most recent last so a polyline
  /// built directly from this list draws in chronological order.
  static Future<List<Map<String, dynamic>>> fetchRecentTrail(
    String officerId, {
    int limit = 200,
  }) async {
    final rows = await supabase
        .from('location_updates')
        .select()
        .eq('officer_id', officerId)
        .order('created_at', ascending: false)
        .limit(limit);
    return (rows as List).cast<Map<String, dynamic>>().reversed.toList();
  }
}