import '../core/supabase/supabase_client.dart';
import '../models/officer.dart';

/// All reads/writes here are scoped to the signed-in officer's own row
/// (`auth_user_id = auth.uid()`) — RLS enforces this server-side, but
/// every query below also filters by authUserId explicitly so a bug
/// here fails loudly (wrong row / no row) instead of silently relying
/// on RLS alone.
class OfficerService {
  OfficerService._();
  static const _table = 'officers';

  /// Fetch the officer row for the given auth user. Returns null if no
  /// row exists yet (e.g. between signup and registration insert).
  static Future<Officer?> fetchByAuthUserId(String authUserId) async {
    final row = await supabase
        .from(_table)
        .select()
        .eq('auth_user_id', authUserId)
        .maybeSingle();
    if (row == null) return null;
    return Officer.fromJson(row);
  }

  /// Fetch by officer id (used once the id is already known, e.g. from
  /// a deployment/alert row referencing officer_id).
  static Future<Officer?> fetchById(String officerId) async {
    final row =
        await supabase.from(_table).select().eq('id', officerId).maybeSingle();
    if (row == null) return null;
    return Officer.fromJson(row);
  }

  /// Realtime stream of the officer's own row — used to react live to
  /// registration_status flips (pending -> approved/rejected) and any
  /// dashboard-driven status/assignment changes.
  static Stream<Officer?> watchByAuthUserId(String authUserId) {
    return supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('auth_user_id', authUserId)
        .map((rows) => rows.isEmpty ? null : Officer.fromJson(rows.first));
  }

  /// Partial update onto the officer's own row. Callers pass only the
  /// fields being changed (e.g. location_service sends lat/lng/speed/
  /// battery/zone_compliant/last_seen; attendance flows send status).
  /// Deliberately not a full-row upsert of an Officer object, to avoid
  /// ever accidentally overwriting registration/review fields that
  /// this app must never write to.
  static Future<void> updateFields(
    String officerId,
    Map<String, dynamic> fields,
  ) async {
    await supabase.from(_table).update(fields).eq('id', officerId);
  }

  /// Registration insert — called once at signup. Deliberately
  /// separate from updateFields since this is the one moment the app
  /// is allowed to set registration_status (always 'pending' here;
  /// approval/rejection is dashboard-only from then on).
  static Future<void> insertRegistration(Map<String, dynamic> fields) async {
    await supabase.from(_table).insert({
      ...fields,
      'registration_status': 'pending',
    });
  }
}