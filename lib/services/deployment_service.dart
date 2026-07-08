import '../core/supabase/supabase_client.dart';
import '../models/deployment.dart';

/// Read-only from the officer app — deployments are created/assigned
/// entirely from the dashboard. This service only ever fetches the one
/// deployment referenced by the officer's own `assigned_deployment_id`.
class DeploymentService {
  DeploymentService._();
  static const _table = 'deployments';

  static Future<Deployment?> fetchById(String deploymentId) async {
    final row = await supabase
        .from(_table)
        .select()
        .eq('id', deploymentId)
        .maybeSingle();
    if (row == null) return null;
    return Deployment.fromJson(row);
  }

  /// Realtime stream so a new assignment (or a change to instructions/
  /// status on the officer's current deployment) reflects live without
  /// requiring a manual refresh. The deployment_provider re-subscribes
  /// this whenever the officer's assigned_deployment_id changes.
  static Stream<Deployment?> watchById(String deploymentId) {
    return supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('id', deploymentId)
        .map((rows) => rows.isEmpty ? null : Deployment.fromJson(rows.first));
  }
}