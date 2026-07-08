import '../core/supabase/supabase_client.dart';
import '../models/unit.dart';

/// Read-only from the officer app (units are dashboard-managed). Only
/// ever fetches the one unit referenced by the officer's own
/// `current_unit_id`, same shape as deployment_service.
class UnitService {
  UnitService._();
  static const _table = 'units';

  static Future<Unit?> fetchById(String unitId) async {
    final row =
        await supabase.from(_table).select().eq('id', unitId).maybeSingle();
    if (row == null) return null;
    return Unit.fromJson(row);
  }

  static Stream<Unit?> watchById(String unitId) {
    return supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('id', unitId)
        .map((rows) => rows.isEmpty ? null : Unit.fromJson(rows.first));
  }
}