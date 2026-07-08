import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/demo_session.dart';
import '../models/attendance_record.dart';
import '../services/attendance_service.dart';
import 'officer_provider.dart';

/// Demo-mode short-circuits added throughout — DELETE along with
/// core/debug/ once real Supabase access is back.
final todayAttendanceProvider = FutureProvider<AttendanceRecord?>((ref) async {
  if (ref.watch(isDemoModeProvider)) {
    return ref.watch(demoTodayAttendanceProvider);
  }
  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  if (officer == null) return null;
  return AttendanceService.fetchToday(officer.id);
});

final attendanceHistoryProvider =
    FutureProvider<List<AttendanceRecord>>((ref) async {
  if (ref.watch(isDemoModeProvider)) {
    return demoAttendanceHistory;
  }
  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  if (officer == null) return [];
  return AttendanceService.fetchHistory(officer.id);
});

class AttendanceController extends StateNotifier<AsyncValue<void>> {
  AttendanceController(this._ref) : super(const AsyncValue.data(null));
  final Ref _ref;

  Future<void> startDuty({String? locationName}) async {
    final officer = _ref.read(currentOfficerProvider).valueOrNull;
    if (officer == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (_ref.read(isDemoModeProvider)) {
        _ref.read(demoTodayAttendanceProvider.notifier).state =
            demoStartDuty();
        return;
      }
      await AttendanceService.startDuty(
        officerId: officer.id,
        locationName: locationName,
      );
    });
    _ref.invalidate(todayAttendanceProvider);
    _ref.invalidate(attendanceHistoryProvider);
  }

  Future<void> endDuty() async {
    final today = _ref.read(todayAttendanceProvider).valueOrNull;
    if (today?.shiftStart == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (_ref.read(isDemoModeProvider)) {
        _ref.read(demoTodayAttendanceProvider.notifier).state =
            demoEndDuty(today!);
        return;
      }
      await AttendanceService.endDuty(
        recordId: today!.id,
        shiftStart: today.shiftStart!,
      );
    });
    _ref.invalidate(todayAttendanceProvider);
    _ref.invalidate(attendanceHistoryProvider);
  }
}

final attendanceControllerProvider =
    StateNotifierProvider<AttendanceController, AsyncValue<void>>((ref) {
  return AttendanceController(ref);
});