import '../core/supabase/supabase_client.dart';
import '../models/attendance_record.dart';

class AttendanceService {
  AttendanceService._();
  static const _table = 'attendance_records';

  /// Start-of-duty insert. `duty_date` is today's date (server
  /// timezone handled by Postgres date column); status starts as
  /// on_duty with no shift_end/duty_hours yet.
  static Future<AttendanceRecord> startDuty({
    required String officerId,
    String? locationName,
  }) async {
    final now = DateTime.now();
    final row = await supabase
        .from(_table)
        .insert({
          'officer_id': officerId,
          'duty_date': now.toIso8601String().split('T').first,
          'shift_start': now.toIso8601String(),
          'status': 'on_duty',
          'location_name': locationName,
        })
        .select()
        .single();
    return AttendanceRecord.fromJson(row);
  }

  /// End-of-duty update. duty_hours is computed here from shift_start
  /// (passed in, since the record already in memory has it) rather
  /// than re-fetched, to avoid an extra round trip.
  static Future<AttendanceRecord> endDuty({
    required String recordId,
    required DateTime shiftStart,
  }) async {
    final now = DateTime.now();
    final hours = now.difference(shiftStart).inMinutes / 60.0;
    final row = await supabase
        .from(_table)
        .update({
          'shift_end': now.toIso8601String(),
          'duty_hours': double.parse(hours.toStringAsFixed(2)),
          'status': 'off_duty',
        })
        .eq('id', recordId)
        .select()
        .single();
    return AttendanceRecord.fromJson(row);
  }

  /// Today's record, if one exists (used to restore duty-timer state
  /// on app relaunch — duty in progress shouldn't reset on restart).
  static Future<AttendanceRecord?> fetchToday(String officerId) async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final row = await supabase
        .from(_table)
        .select()
        .eq('officer_id', officerId)
        .eq('duty_date', today)
        .maybeSingle();
    if (row == null) return null;
    return AttendanceRecord.fromJson(row);
  }

  static Future<List<AttendanceRecord>> fetchHistory(
    String officerId, {
    int limit = 30,
  }) async {
    final rows = await supabase
        .from(_table)
        .select()
        .eq('officer_id', officerId)
        .order('duty_date', ascending: false)
        .limit(limit);
    return (rows as List)
        .map((r) => AttendanceRecord.fromJson(r as Map<String, dynamic>))
        .toList();
  }
}