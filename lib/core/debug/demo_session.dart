import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/attendance_record.dart';
import '../../models/deployment.dart';
import '../../models/officer.dart';
import '../../models/officer_alert.dart';
import '../../models/unit.dart';
import '../../models/video_request.dart';
import '../utils/geo_utils.dart';

/// Demo-mode bypass — lets the app be navigated end-to-end for the pitch
/// without a reachable Supabase project. Off by default; only flips on when
/// "Continue in Demo Mode" is tapped on the login screen.
///
/// DELETE this file + every call site referencing it once real Supabase
/// access is back.
final isDemoModeProvider = StateProvider<bool>((ref) => false);

final demoOfficer = Officer(
  id: 'demo-officer-id',
  authUserId: 'demo-auth-user-id',
  name: 'Test Officer',
  rank: 'Sub-Inspector',
  badgeNumber: 'DEMO-001',
  phone: '9999999999',
  email: 'demo@nirikshan.test',
  district: 'Demo District',
  station: 'Demo Station',
  status: OfficerStatus.available,
  registrationStatus: RegistrationStatus.approved,
  currentUnitId: 'demo-unit-id',
  assignedDeploymentId: 'demo-deployment-id',
  latitude: 13.0418,
  longitude: 80.2341,
  zoneCompliant: true,
  batteryLevel: 82,
  lastSeen: DateTime.now(),
  registeredAt: DateTime.now(),
);

final demoDeployment = Deployment(
  id: 'demo-deployment-id',
  title: 'Perimeter Watch — Sector 4',
  locationName: 'T. Nagar, Chennai',
  zoneType: ZoneType.circle,
  centerLat: 13.0418,
  centerLng: 80.2341,
  radiusMeters: 500,
  priority: DeploymentPriority.high,
  instructions:
      'Maintain visible presence at the marked perimeter. Report any '
      'unauthorized access immediately.',
  status: DeploymentStatus.active,
  startsAt: DateTime.now().subtract(const Duration(hours: 1)),
  endsAt: DateTime.now().add(const Duration(hours: 5)),
);

final demoUnit = Unit(
  id: 'demo-unit-id',
  name: 'Patrol Unit 7',
  type: UnitType.patrol,
  status: 'active',
  vehicleNumber: 'TN-07-PA-1234',
  latitude: 13.0418,
  longitude: 80.2341,
  batteryLevel: 76,
  lastUpdated: DateTime.now(),
);

final demoAlerts = [
  OfficerAlert(
    id: 'demo-alert-1',
    officerId: 'demo-officer-id',
    type: AlertType.geofenceBreach,
    title: 'Zone Status Update',
    message: 'Officer position is currently outside the assigned zone.',
    latitude: 13.0430,
    longitude: 80.2355,
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
  ),
  OfficerAlert(
    id: 'demo-alert-2',
    officerId: 'demo-officer-id',
    type: AlertType.lowBattery,
    title: 'Battery Level Notice',
    message: 'Device battery level is low and may affect location reporting.',
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
  ),
];

final demoVideoRequest = VideoRequest(
  id: 'demo-video-request-id',
  officerId: 'demo-officer-id',
  requestedBy: 'demo-supervisor-id',
  status: VideoRequestStatus.pending,
  requestedAt: DateTime.now().subtract(const Duration(minutes: 4)),
);

final demoTrail = [
  const GeoPoint(13.0400, 80.2320),
  const GeoPoint(13.0405, 80.2328),
  const GeoPoint(13.0410, 80.2333),
  const GeoPoint(13.0415, 80.2338),
  const GeoPoint(13.0418, 80.2341),
];

final demoAttendanceHistory = [
  AttendanceRecord(
    id: 'demo-att-1',
    officerId: 'demo-officer-id',
    dutyDate: DateTime.now().subtract(const Duration(days: 1)),
    shiftStart: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
    shiftEnd: DateTime.now().subtract(const Duration(days: 1)),
    dutyHours: 8.0,
    status: AttendanceStatus.offDuty,
  ),
  AttendanceRecord(
    id: 'demo-att-2',
    officerId: 'demo-officer-id',
    dutyDate: DateTime.now().subtract(const Duration(days: 2)),
    shiftStart: DateTime.now().subtract(const Duration(days: 2, hours: 7)),
    shiftEnd: DateTime.now().subtract(const Duration(days: 2)),
    dutyHours: 7.0,
    status: AttendanceStatus.offDuty,
  ),
];

/// Mutable in-memory "today" record for demo mode's start/end duty flow,
/// since there's no backend to persist it against. Starts as null (no
/// record yet, matching a real fresh day).
final demoTodayAttendanceProvider = StateProvider<AttendanceRecord?>((ref) => null);

AttendanceRecord demoStartDuty() {
  final now = DateTime.now();
  return AttendanceRecord(
    id: 'demo-att-today',
    officerId: 'demo-officer-id',
    dutyDate: now,
    shiftStart: now,
    status: AttendanceStatus.onDuty,
  );
}

AttendanceRecord demoEndDuty(AttendanceRecord today) {
  final now = DateTime.now();
  final hours = now.difference(today.shiftStart!).inMinutes / 60.0;
  return today.copyWith(
    shiftEnd: now,
    dutyHours: double.parse(hours.toStringAsFixed(2)),
    status: AttendanceStatus.offDuty,
  );
}