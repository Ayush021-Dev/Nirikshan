import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/demo_session.dart';
import '../models/deployment.dart';
import '../services/deployment_service.dart';
import 'officer_provider.dart';

/// The officer's currently assigned deployment, kept live via Realtime.
/// Re-subscribes automatically whenever assignedDeploymentId changes.
///
/// Demo-mode short-circuit added at the top — DELETE that block along with
/// core/debug/ once real Supabase access is back.
final currentDeploymentProvider = StreamProvider<Deployment?>((ref) {
  if (ref.watch(isDemoModeProvider)) {
    return Stream.value(demoDeployment);
  }

  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  final deploymentId = officer?.assignedDeploymentId;
  if (deploymentId == null) return Stream.value(null);
  return DeploymentService.watchById(deploymentId);
});