import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/demo_session.dart';
import '../models/officer_alert.dart';
import '../services/alert_service.dart';
import 'officer_provider.dart';

/// Not in the original PRD file list — added because alert_history_screen
/// and sos_confirm_sheet need a live stream + a raise-SOS action.
///
/// Demo-mode short-circuit — DELETE that block along with core/debug/
/// once real Supabase access is back.
final alertHistoryProvider = StreamProvider<List<OfficerAlert>>((ref) {
  if (ref.watch(isDemoModeProvider)) {
    return Stream.value(demoAlerts);
  }
  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  if (officer == null) return Stream.value(<OfficerAlert>[]);
  return AlertService.watchHistory(officer.id);
});

class SosController extends StateNotifier<AsyncValue<void>> {
  SosController(this._ref) : super(const AsyncValue.data(null));
  final Ref _ref;

  Future<void> send() async {
    final officer = _ref.read(currentOfficerProvider).valueOrNull;
    if (officer == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (_ref.read(isDemoModeProvider)) return; // no-op in demo mode
      await AlertService.raiseSos(
        officerId: officer.id,
        latitude: officer.latitude,
        longitude: officer.longitude,
      );
    });
  }
}

final sosControllerProvider =
    StateNotifierProvider<SosController, AsyncValue<void>>((ref) {
  return SosController(ref);
});