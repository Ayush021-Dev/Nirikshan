import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/demo_session.dart';
import '../models/unit.dart';
import '../services/unit_service.dart';
import 'officer_provider.dart';

/// Not in the original PRD file list — added since profile_screen needs
/// the officer's unit details and no unit fetch existed anywhere.
///
/// Demo-mode short-circuit — DELETE that block along with core/debug/
/// once real Supabase access is back.
final currentUnitProvider = StreamProvider<Unit?>((ref) {
  if (ref.watch(isDemoModeProvider)) {
    return Stream.value(demoUnit);
  }
  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  final unitId = officer?.currentUnitId;
  if (unitId == null) return Stream.value(null);
  return UnitService.watchById(unitId);
});