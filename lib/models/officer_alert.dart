/// Mirrors the Postgres `alert_type` enum.
enum AlertType {
  sos,
  geofenceBreach,
  lowBattery,
  videoResponse;

  static AlertType fromString(String? value) {
    switch (value) {
      case 'sos':
        return AlertType.sos;
      case 'geofence_breach':
        return AlertType.geofenceBreach;
      case 'low_battery':
        return AlertType.lowBattery;
      case 'video_response':
        return AlertType.videoResponse;
      default:
        return AlertType.sos;
    }
  }

  String toPostgresValue() {
    switch (this) {
      case AlertType.sos:
        return 'sos';
      case AlertType.geofenceBreach:
        return 'geofence_breach';
      case AlertType.lowBattery:
        return 'low_battery';
      case AlertType.videoResponse:
        return 'video_response';
    }
  }
}

/// Plain Dart model for the `officer_alerts` table.
///
/// Used both ways: the alert service inserts new rows (SOS, geofence
/// breach, low battery) and the alert history screen reads them back
/// via Realtime. `title`/`message` are expected to already be
/// pre-written in neutral/procedural tone by whichever service
/// constructs the alert — see app_strings.dart conventions — this
/// model itself has no opinion on copy.
class OfficerAlert {
  final String id;
  final String officerId;
  final AlertType type;
  final String title;
  final String message;
  final double? latitude;
  final double? longitude;
  final bool acknowledged;
  final DateTime? acknowledgedAt;
  final DateTime createdAt;

  const OfficerAlert({
    required this.id,
    required this.officerId,
    required this.type,
    required this.title,
    required this.message,
    this.latitude,
    this.longitude,
    this.acknowledged = false,
    this.acknowledgedAt,
    required this.createdAt,
  });

  factory OfficerAlert.fromJson(Map<String, dynamic> json) {
    return OfficerAlert(
      id: json['id'] as String,
      officerId: json['officer_id'] as String,
      type: AlertType.fromString(json['type'] as String?),
      title: json['title'] as String,
      message: json['message'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      acknowledged: json['acknowledged'] as bool? ?? false,
      acknowledgedAt: json['acknowledged_at'] == null
          ? null
          : DateTime.parse(json['acknowledged_at'] as String),
      // Falls back to now() only if a row genuinely has no
      // created_at, which shouldn't happen against the real schema —
      // this just keeps fromJson from throwing on a malformed/partial
      // row during a Realtime payload edge case.
      createdAt: json['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(json['created_at'] as String),
    );
  }

  /// Used for the insert call when the officer app raises a new
  /// alert (SOS, geofence breach, low battery). `id`/`createdAt` are
  /// left out here since those are DB-generated on insert — the
  /// alert service should build the insert payload from the
  /// individual fields rather than calling toJson() wholesale on a
  /// client-constructed instance.
  Map<String, dynamic> toInsertJson() {
    return {
      'officer_id': officerId,
      'type': type.toPostgresValue(),
      'title': title,
      'message': message,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}