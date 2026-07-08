/// Mirrors the Postgres `attendance_status` enum.
enum AttendanceStatus {
  onDuty,
  offDuty,
  missed,
  late;

  /// Postgres enum values use snake_case (`on_duty`, `off_duty`),
  /// Dart convention is camelCase — this maps between the two rather
  /// than relying on `.name` matching directly, unlike the other
  /// enums in this app where the Postgres value happens to already be
  /// a valid Dart identifier.
  static AttendanceStatus fromString(String? value) {
    switch (value) {
      case 'on_duty':
        return AttendanceStatus.onDuty;
      case 'off_duty':
        return AttendanceStatus.offDuty;
      case 'missed':
        return AttendanceStatus.missed;
      case 'late':
        return AttendanceStatus.late;
      default:
        return AttendanceStatus.offDuty;
    }
  }

  String toPostgresValue() {
    switch (this) {
      case AttendanceStatus.onDuty:
        return 'on_duty';
      case AttendanceStatus.offDuty:
        return 'off_duty';
      case AttendanceStatus.missed:
        return 'missed';
      case AttendanceStatus.late:
        return 'late';
    }
  }
}

/// Plain Dart model for the `attendance_records` table.
class AttendanceRecord {
  final String id;
  final String officerId;
  final DateTime dutyDate;
  final DateTime? shiftStart;
  final DateTime? shiftEnd;
  final double? dutyHours;
  final AttendanceStatus status;
  final String? locationName;
  final String? documentedBy;

  const AttendanceRecord({
    required this.id,
    required this.officerId,
    required this.dutyDate,
    this.shiftStart,
    this.shiftEnd,
    this.dutyHours,
    required this.status,
    this.locationName,
    this.documentedBy,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      officerId: json['officer_id'] as String,
      dutyDate: DateTime.parse(json['duty_date'] as String),
      shiftStart: json['shift_start'] == null
          ? null
          : DateTime.parse(json['shift_start'] as String),
      shiftEnd: json['shift_end'] == null
          ? null
          : DateTime.parse(json['shift_end'] as String),
      dutyHours: (json['duty_hours'] as num?)?.toDouble(),
      status: AttendanceStatus.fromString(json['status'] as String?),
      locationName: json['location_name'] as String?,
      documentedBy: json['documented_by'] as String?,
    );
  }

  /// Used for both the initial insert (start of duty: id/officerId/
  /// dutyDate/shiftStart/status) and the later update (end of duty:
  /// shiftEnd/dutyHours/status) — the attendance service decides which
  /// subset of these fields to actually send on each call rather than
  /// always sending the full row, since Supabase upsert/update calls
  /// should only include the columns being changed.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'officer_id': officerId,
      'duty_date': dutyDate.toIso8601String().split('T').first,
      'shift_start': shiftStart?.toIso8601String(),
      'shift_end': shiftEnd?.toIso8601String(),
      'duty_hours': dutyHours,
      'status': status.toPostgresValue(),
      'location_name': locationName,
      'documented_by': documentedBy,
    };
  }

  AttendanceRecord copyWith({
    DateTime? shiftEnd,
    double? dutyHours,
    AttendanceStatus? status,
  }) {
    return AttendanceRecord(
      id: id,
      officerId: officerId,
      dutyDate: dutyDate,
      shiftStart: shiftStart,
      shiftEnd: shiftEnd ?? this.shiftEnd,
      dutyHours: dutyHours ?? this.dutyHours,
      status: status ?? this.status,
      locationName: locationName,
      documentedBy: documentedBy,
    );
  }
}