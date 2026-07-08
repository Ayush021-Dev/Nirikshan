import '../core/supabase/supabase_client.dart';
import '../models/video_request.dart';

/// Requests are dashboard-created; the officer app only reads its own
/// requests (Realtime) and updates status/timestamps in response to
/// accept/decline/end actions taken on this screen.
class VideoRequestService {
  VideoRequestService._();
  static const _table = 'video_requests';

  static Stream<VideoRequest?> watchLatest(String officerId) {
    return supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('officer_id', officerId)
        .order('requested_at', ascending: false)
        .map((rows) => rows.isEmpty ? null : VideoRequest.fromJson(rows.first));
  }

  static Future<void> respond({
    required String requestId,
    required bool accept,
  }) async {
    await supabase.from(_table).update({
      'status': accept ? 'active' : 'declined',
      'responded_at': DateTime.now().toIso8601String(),
    }).eq('id', requestId);
  }

  static Future<void> end(String requestId) async {
    await supabase.from(_table).update({
      'status': 'ended',
      'ended_at': DateTime.now().toIso8601String(),
    }).eq('id', requestId);
  }
}