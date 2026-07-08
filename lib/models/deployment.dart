import '../core/utils/geo_utils.dart';

/// Mirrors the Postgres `zone_type` enum.
enum ZoneType {
  pin,
  circle,
  polygon;

  static ZoneType fromString(String? value) {
    return ZoneType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ZoneType.pin,
    );
  }
}

/// Mirrors the Postgres `priority` enum.
enum DeploymentPriority {
  low,
  medium,
  high,
  emergency;

  static DeploymentPriority fromString(String? value) {
    return DeploymentPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DeploymentPriority.low,
    );
  }
}

/// Mirrors the Postgres `deployment_status` enum.
enum DeploymentStatus {
  created,
  assigned,
  active,
  completed,
  cancelled;

  static DeploymentStatus fromString(String? value) {
    return DeploymentStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DeploymentStatus.created,
    );
  }
}

/// Plain Dart model for the `deployments` table.
///
/// `polygonCoordinates` is pre-parsed into `List<GeoPoint>` at
/// construction time (via GeoUtils.parsePolygonCoordinates) so the
/// deployment screen and geofence check can hand it straight to
/// `GeoUtils.isWithinZone` without re-parsing raw jsonb each time.
class Deployment {
  final String id;
  final String title;
  final String locationName;
  final ZoneType zoneType;
  final double? centerLat;
  final double? centerLng;
  final double? radiusMeters;
  final List<GeoPoint> polygonCoordinates;
  final DeploymentPriority priority;
  final String? instructions;
  final DeploymentStatus status;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const Deployment({
    required this.id,
    required this.title,
    required this.locationName,
    required this.zoneType,
    this.centerLat,
    this.centerLng,
    this.radiusMeters,
    this.polygonCoordinates = const [],
    required this.priority,
    this.instructions,
    required this.status,
    this.startsAt,
    this.endsAt,
  });

  factory Deployment.fromJson(Map<String, dynamic> json) {
    return Deployment(
      id: json['id'] as String,
      title: json['title'] as String,
      locationName: json['location_name'] as String,
      zoneType: ZoneType.fromString(json['zone_type'] as String?),
      centerLat: (json['center_lat'] as num?)?.toDouble(),
      centerLng: (json['center_lng'] as num?)?.toDouble(),
      radiusMeters: (json['radius_meters'] as num?)?.toDouble(),
      polygonCoordinates:
          GeoUtils.parsePolygonCoordinates(json['polygon_coordinates']),
      priority: DeploymentPriority.fromString(json['priority'] as String?),
      instructions: json['instructions'] as String?,
      status: DeploymentStatus.fromString(json['status'] as String?),
      startsAt: json['starts_at'] == null
          ? null
          : DateTime.parse(json['starts_at'] as String),
      endsAt: json['ends_at'] == null
          ? null
          : DateTime.parse(json['ends_at'] as String),
    );
  }

  /// Read-only from the officer app (deployments are dashboard-created
  /// and assigned). toJson kept for local caching/debug use only.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location_name': locationName,
      'zone_type': zoneType.name,
      'center_lat': centerLat,
      'center_lng': centerLng,
      'radius_meters': radiusMeters,
      'polygon_coordinates':
          polygonCoordinates.map((p) => p.toJson()).toList(),
      'priority': priority.name,
      'instructions': instructions,
      'status': status.name,
      'starts_at': startsAt?.toIso8601String(),
      'ends_at': endsAt?.toIso8601String(),
    };
  }

  /// Convenience passthrough so callers (e.g. the tracking/geofence
  /// service) don't need to know the zone-type-specific field wiring —
  /// they just pass the officer's current position.
  bool isPositionWithinZone({
    required double pointLat,
    required double pointLng,
  }) {
    return GeoUtils.isWithinZone(
      zoneType: zoneType.name,
      pointLat: pointLat,
      pointLng: pointLng,
      centerLat: centerLat,
      centerLng: centerLng,
      radiusMeters: radiusMeters,
      polygon: polygonCoordinates,
    );
  }
}