import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/demo_session.dart';
import '../models/video_request.dart';
import '../services/video_request_service.dart';
import 'officer_provider.dart';

/// Not in the original PRD file list — added for video_request_screen's
/// live stream + respond/end action.
///
/// Demo-mode short-circuit — DELETE that block along with core/debug/
/// once real Supabase access is back.
final latestVideoRequestProvider = StreamProvider<VideoRequest?>((ref) {
  if (ref.watch(isDemoModeProvider)) {
    return Stream.value(demoVideoRequest);
  }
  final officer = ref.watch(currentOfficerProvider).valueOrNull;
  if (officer == null) return Stream.value(null);
  return VideoRequestService.watchLatest(officer.id);
});

class VideoRequestController extends StateNotifier<AsyncValue<void>> {
  VideoRequestController(this._ref) : super(const AsyncValue.data(null));
  final Ref _ref;

  Future<void> respond({required String requestId, required bool accept}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (_ref.read(isDemoModeProvider)) return;
      await VideoRequestService.respond(requestId: requestId, accept: accept);
    });
  }

  Future<void> end(String requestId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (_ref.read(isDemoModeProvider)) return;
      await VideoRequestService.end(requestId);
    });
  }
}

final videoRequestControllerProvider =
    StateNotifierProvider<VideoRequestController, AsyncValue<void>>((ref) {
  return VideoRequestController(ref);
});