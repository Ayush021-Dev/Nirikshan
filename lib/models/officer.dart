/// Mirrors the Postgres `officer_status` enum.
enum OfficerStatus {
  available,
  deployed,
  offline,
  emergency;

  static OfficerStatus fromString(String? value) {
    return OfficerStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => OfficerStatus.offline,
    );
  }
}

/// Mirrors the Postgres `registration_status` enum.
enum RegistrationStatus {
  pending,
  approved,
  rejected;

  static RegistrationStatus fromString(String? value) {
    return RegistrationStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RegistrationStatus.pending,
    );
  }
}

/// Plain Dart model for the `officers` table. Fields map 1:1 to
/// columns; nullable fields reflect columns that are genuinely
/// optional at some point in the officer lifecycle (e.g. no unit or
/// deployment assigned yet, no GPS fix taken yet).
class Officer {
  final String id;
  final String authUserId;
  final String name;
  final String rank;
  final String badgeNumber;
  final String phone;
  final String email;
  final String district;
  final String station;
  final OfficerStatus status;
  final RegistrationStatus registrationStatus;
  final String? currentUnitId;
  final String? assignedDeploymentId;
  final String? assignedZoneName;
  final double? latitude;
  final double? longitude;
  final bool? zoneCompliant;
  final double? speedKph;
  final int? batteryLevel;
  final DateTime? lastSeen;
  final DateTime registeredAt;
  final DateTime? reviewedAt;
  final String? reviewNote;

  const Officer({
    required this.id,
    required this.authUserId,
    required this.name,
    required this.rank,
    required this.badgeNumber,
    required this.phone,
    required this.email,
    required this.district,
    required this.station,
    required this.status,
    required this.registrationStatus,
    this.currentUnitId,
    this.assignedDeploymentId,
    this.assignedZoneName,
    this.latitude,
    this.longitude,
    this.zoneCompliant,
    this.speedKph,
    this.batteryLevel,
    this.lastSeen,
    required this.registeredAt,
    this.reviewedAt,
    this.reviewNote,
  });

  factory Officer.fromJson(Map<String, dynamic> json) {
    return Officer(
      id: json['id'] as String,
      authUserId: json['auth_user_id'] as String,
      name: json['name'] as String,
      rank: json['rank'] as String,
      badgeNumber: json['badge_number'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      district: json['district'] as String,
      station: json['station'] as String,
      status: OfficerStatus.fromString(json['status'] as String?),
      registrationStatus:
          RegistrationStatus.fromString(json['registration_status'] as String?),
      currentUnitId: json['current_unit_id'] as String?,
      assignedDeploymentId: json['assigned_deployment_id'] as String?,
      assignedZoneName: json['assigned_zone_name'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      zoneCompliant: json['zone_compliant'] as bool?,
      speedKph: (json['speed_kph'] as num?)?.toDouble(),
      batteryLevel: (json['battery_level'] as num?)?.toInt(),
      lastSeen: json['last_seen'] == null
          ? null
          : DateTime.parse(json['last_seen'] as String),
      registeredAt: DateTime.parse(json['registered_at'] as String),
      reviewedAt: json['reviewed_at'] == null
          ? null
          : DateTime.parse(json['reviewed_at'] as String),
      reviewNote: json['review_note'] as String?,
    );
  }

  /// Only includes columns the officer app is actually allowed to
  /// write under RLS (own profile fields + live tracking fields).
  /// Registration/review fields are intentionally excluded here since
  /// those are dashboard-owned — this app only ever inserts them once
  /// at signup via a separate insert, never updates them afterward.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'auth_user_id': authUserId,
      'name': name,
      'rank': rank,
      'badge_number': badgeNumber,
      'phone': phone,
      'email': email,
      'district': district,
      'station': station,
      'status': status.name,
      'registration_status': registrationStatus.name,
      'current_unit_id': currentUnitId,
      'assigned_deployment_id': assignedDeploymentId,
      'assigned_zone_name': assignedZoneName,
      'latitude': latitude,
      'longitude': longitude,
      'zone_compliant': zoneCompliant,
      'speed_kph': speedKph,
      'battery_level': batteryLevel,
      'last_seen': lastSeen?.toIso8601String(),
      'registered_at': registeredAt.toIso8601String(),
      'reviewed_at': reviewedAt?.toIso8601String(),
      'review_note': reviewNote,
    };
  }

  Officer copyWith({
    OfficerStatus? status,
    RegistrationStatus? registrationStatus,
    String? currentUnitId,
    String? assignedDeploymentId,
    String? assignedZoneName,
    double? latitude,
    double? longitude,
    bool? zoneCompliant,
    double? speedKph,
    int? batteryLevel,
    DateTime? lastSeen,
    DateTime? reviewedAt,
    String? reviewNote,
  }) {
    return Officer(
      id: id,
      authUserId: authUserId,
      name: name,
      rank: rank,
      badgeNumber: badgeNumber,
      phone: phone,
      email: email,
      district: district,
      station: station,
      status: status ?? this.status,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      currentUnitId: currentUnitId ?? this.currentUnitId,
      assignedDeploymentId: assignedDeploymentId ?? this.assignedDeploymentId,
      assignedZoneName: assignedZoneName ?? this.assignedZoneName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      zoneCompliant: zoneCompliant ?? this.zoneCompliant,
      speedKph: speedKph ?? this.speedKph,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      lastSeen: lastSeen ?? this.lastSeen,
      registeredAt: registeredAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewNote: reviewNote ?? this.reviewNote,
    );
  }
}