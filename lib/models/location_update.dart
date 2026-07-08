/// Plain Dart model for the `location_updates` table — the append-only
/// history log written alongside every live location upsert onto the
/// officer's own `officers` row. Used to build the trail polyline on
/// the tracking screen.
class LocationUpdate {
  final String id;
  final String officerId;
  final String? unitId;
  final double latitude;
  final double longitude;
  final double? speedKph;
  final int? batteryLevel;
  final bool? zoneCompliant;
  final DateTime createdAt;

  const LocationUpdate({
    required this.id,
    required this.officerId,
    this.unitId,
    required this.latitude,
    required this.longitude,
    this.speedKph,
    this.batteryLevel,
    this.zoneCompliant,
    required this.createdAt,
  });

  factory LocationUpdate.fromJson(Map<String, dynamic> json) {
    return LocationUpdate(
      id: json['id'] as String,
      officerId: json['officer_id'] as String,
      unitId: json['unit_id'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      speedKph: (json['speed_kph'] as num?)?.toDouble(),
      batteryLevel: (json['battery_level'] as num?)?.toInt(),
      zoneCompliant: json['zone_compliant'] as bool?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Insert-only payload — `id`/`createdAt` are DB-generated. This is
  /// what `location_service.dart` will call on every GPS tick to
  /// append a new history row (separate from the upsert onto the
  /// officer's own row, which is a different write).
  Map<String, dynamic> toInsertJson() {
    return {
      'officer_id': officerId,
      'unit_id': unitId,
      'latitude': latitude,
      'longitude': longitude,
      'speed_kph': speedKph,
      'battery_level': batteryLevel,
      'zone_compliant': zoneCompliant,
    };
  }
}