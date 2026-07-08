import 'dart:math' as math;

/// Simple lat/lng pair used for polygon vertices and ad-hoc points.
/// Kept independent of any mapping package's point type so this file
/// has zero dependencies beyond dart:math.
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  factory GeoPoint.fromJson(Map<String, dynamic> json) => GeoPoint(
        (json['lat'] as num).toDouble(),
        (json['lng'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {'lat': latitude, 'lng': longitude};
}

/// Geo helper functions used by geofence checks (deployment zones) and
/// the tracking screen (trail distance, etc). No Flutter/Supabase
/// dependencies — pure Dart math, safe to unit test in isolation.
class GeoUtils {
  GeoUtils._();

  static const double _earthRadiusMeters = 6371000;

  /// Great-circle distance between two points, in meters.
  /// Standard haversine formula.
  static double distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);

  /// Circle zone check: true if the point is within [radiusMeters] of
  /// (centerLat, centerLng).
  static bool isInsideCircle({
    required double pointLat,
    required double pointLng,
    required double centerLat,
    required double centerLng,
    required double radiusMeters,
  }) {
    return distanceMeters(pointLat, pointLng, centerLat, centerLng) <=
        radiusMeters;
  }

  /// Polygon zone check using the standard ray-casting algorithm.
  /// [polygon] should be the ordered list of vertices from
  /// `deployments.polygon_coordinates`. Works for simple (non
  /// self-intersecting) polygons, which is what the deployment zone
  /// editor on the dashboard produces.
  static bool isInsidePolygon({
    required double pointLat,
    required double pointLng,
    required List<GeoPoint> polygon,
  }) {
    if (polygon.length < 3) return false;

    bool inside = false;
    for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final xi = polygon[i].latitude;
      final yi = polygon[i].longitude;
      final xj = polygon[j].latitude;
      final yj = polygon[j].longitude;

      final intersects = ((yi > pointLng) != (yj > pointLng)) &&
          (pointLat <
              (xj - xi) * (pointLng - yi) / (yj - yi + 1e-12) + xi);

      if (intersects) inside = !inside;
    }
    return inside;
  }

  /// Parses the raw jsonb `polygon_coordinates` column (a list of
  /// {lat, lng} maps) into a list of [GeoPoint]. Returns an empty list
  /// on anything unexpected rather than throwing, since a malformed
  /// zone shouldn't crash the compliance check — it should just fail
  /// the "inside zone" test safely.
  static List<GeoPoint> parsePolygonCoordinates(dynamic raw) {
    if (raw is! List) return [];
    final points = <GeoPoint>[];
    for (final entry in raw) {
      if (entry is Map<String, dynamic>) {
        try {
          points.add(GeoPoint.fromJson(entry));
        } catch (_) {
          // Skip malformed vertex, keep the rest of the polygon usable.
        }
      }
    }
    return points;
  }

  /// Single entry point used by the geofence check regardless of zone
  /// type. Returns true if the officer's current position satisfies
  /// the deployment's zone.
  static bool isWithinZone({
    required String zoneType, // 'pin' | 'circle' | 'polygon'
    required double pointLat,
    required double pointLng,
    double? centerLat,
    double? centerLng,
    double? radiusMeters,
    List<GeoPoint>? polygon,
  }) {
    switch (zoneType) {
      case 'circle':
        if (centerLat == null || centerLng == null || radiusMeters == null) {
          return false;
        }
        return isInsideCircle(
          pointLat: pointLat,
          pointLng: pointLng,
          centerLat: centerLat,
          centerLng: centerLng,
          radiusMeters: radiusMeters,
        );
      case 'polygon':
        if (polygon == null || polygon.isEmpty) return false;
        return isInsidePolygon(
          pointLat: pointLat,
          pointLng: pointLng,
          polygon: polygon,
        );
      case 'pin':
        // A pin zone has no enclosed area — treat "within" as always
        // true so it never generates a false geofence breach. Pin
        // deployments are informational markers, not enforced zones.
        return true;
      default:
        return false;
    }
  }
}