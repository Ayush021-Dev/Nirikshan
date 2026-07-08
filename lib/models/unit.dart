/// Mirrors the Postgres `unit_type` enum.
enum UnitType {
  patrol,
  traffic,
  emergency,
  special;

  static UnitType fromString(String? value) {
    return UnitType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UnitType.patrol,
    );
  }
}

/// Plain Dart model for the `units` table.
///
/// NOTE: `unit_status` values weren't enumerated in the schema notes
/// (unlike officer_status/deployment_status/etc, which were spelled
/// out explicitly) — so unlike the other status fields in this app,
/// `status` here is kept as a raw String rather than guessed into an
/// enum. Guessing wrong values would silently coerce real statuses to
/// a fallback and hide data. Worth confirming the actual values from
/// the dashboard/schema and tightening this to an enum later — flag
/// left here intentionally.
class Unit {
  final String id;
  final String name;
  final UnitType type;
  final String status;
  final String? leaderOfficerId;
  final String? vehicleNumber;
  final double? latitude;
  final double? longitude;
  final String? assignedDeploymentId;
  final int? batteryLevel;
  final DateTime? lastUpdated;

  const Unit({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.leaderOfficerId,
    this.vehicleNumber,
    this.latitude,
    this.longitude,
    this.assignedDeploymentId,
    this.batteryLevel,
    this.lastUpdated,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id'] as String,
      name: json['name'] as String,
      type: UnitType.fromString(json['type'] as String?),
      status: json['status'] as String? ?? 'unknown',
      leaderOfficerId: json['leader_officer_id'] as String?,
      vehicleNumber: json['vehicle_number'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      assignedDeploymentId: json['assigned_deployment_id'] as String?,
      batteryLevel: (json['battery_level'] as num?)?.toInt(),
      lastUpdated: json['last_updated'] == null
          ? null
          : DateTime.parse(json['last_updated'] as String),
    );
  }

  /// The officer app only ever reads units (read-only per the PRD —
  /// "No CRUD, that's dashboard-only"). toJson is included for
  /// completeness/local caching, not because this app writes units.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'status': status,
      'leader_officer_id': leaderOfficerId,
      'vehicle_number': vehicleNumber,
      'latitude': latitude,
      'longitude': longitude,
      'assigned_deployment_id': assignedDeploymentId,
      'battery_level': batteryLevel,
      'last_updated': lastUpdated?.toIso8601String(),
    };
  }
}