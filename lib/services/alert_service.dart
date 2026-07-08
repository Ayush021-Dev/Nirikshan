import '../core/constants/app_strings.dart';
import '../core/supabase/supabase_client.dart';
import '../models/officer_alert.dart';

/// Alert copy is centralized here (using AppStrings) rather than left
/// to callers, so every SOS/geofence/low-battery alert gets the same
/// neutral, procedural title/message regardless of which screen or
/// service triggers it.
class AlertService {
  AlertService._();
  static const _table = 'officer_alerts';

  static Future<void> raiseSos({
    required String officerId,
    double? latitude,
    double? longitude,
  }) async {
    final alert = OfficerAlert(
      id: '', // ignored by toInsertJson, DB-generated
      officerId: officerId,
      type: AlertType.sos,
      title: AppStrings.alertSosTitle,
      message: AppStrings.alertSosMessage,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(), // ignored by toInsertJson, DB-generated
    );
    await supabase.from(_table).insert(alert.toInsertJson());
  }

  static Future<void> raiseGeofenceBreach({
    required String officerId,
    required double latitude,
    required double longitude,
  }) async {
    final alert = OfficerAlert(
      id: '',
      officerId: officerId,
      type: AlertType.geofenceBreach,
      title: AppStrings.alertGeofenceBreachTitle,
      message: AppStrings.alertGeofenceBreachMessage,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(),
    );
    await supabase.from(_table).insert(alert.toInsertJson());
  }

  static Future<void> raiseLowBattery({
    required String officerId,
    double? latitude,
    double? longitude,
  }) async {
    final alert = OfficerAlert(
      id: '',
      officerId: officerId,
      type: AlertType.lowBattery,
      title: AppStrings.alertLowBatteryTitle,
      message: AppStrings.alertLowBatteryMessage,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(),
    );
    await supabase.from(_table).insert(alert.toInsertJson());
  }

  /// One-time fetch for initial screen load (Realtime stream below
  /// supplements this, per the "pull-to-refresh as supplement, not
  /// replacement" requirement).
  static Future<List<OfficerAlert>> fetchHistory(String officerId) async {
    final rows = await supabase
        .from(_table)
        .select()
        .eq('officer_id', officerId)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((r) => OfficerAlert.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  static Stream<List<OfficerAlert>> watchHistory(String officerId) {
    return supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('officer_id', officerId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(OfficerAlert.fromJson).toList());
  }
}