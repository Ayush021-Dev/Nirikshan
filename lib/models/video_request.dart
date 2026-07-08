/// Mirrors the Postgres `video_request_status` enum. Exact values weren't
/// enumerated in the schema notes (unlike alert_type/priority/etc) —
/// modeling pending/active/declined/ended as implied by the PRD's request/
/// response description. Flagged here since, like unit.status, this is
/// inferred rather than confirmed against the live enum.
enum VideoRequestStatus {
  pending,
  active,
  declined,
  ended;

  static VideoRequestStatus fromString(String? value) {
    return VideoRequestStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => VideoRequestStatus.pending,
    );
  }
}

/// Plain Dart model for the `video_requests` table. The officer app only
/// reads its own requests + responds to pending ones — requests are
/// created by the dashboard (`requested_by`). The actual video call is
/// stubbed/mocked per the PRD; this model only carries request/response
/// state.
class VideoRequest {
  final String id;
  final String officerId;
  final String requestedBy;
  final VideoRequestStatus status;
  final DateTime requestedAt;
  final DateTime? respondedAt;
  final DateTime? endedAt;

  const VideoRequest({
    required this.id,
    required this.officerId,
    required this.requestedBy,
    required this.status,
    required this.requestedAt,
    this.respondedAt,
    this.endedAt,
  });

  factory VideoRequest.fromJson(Map<String, dynamic> json) {
    return VideoRequest(
      id: json['id'] as String,
      officerId: json['officer_id'] as String,
      requestedBy: json['requested_by'] as String,
      status: VideoRequestStatus.fromString(json['status'] as String?),
      requestedAt: DateTime.parse(json['requested_at'] as String),
      respondedAt: json['responded_at'] == null
          ? null
          : DateTime.parse(json['responded_at'] as String),
      endedAt: json['ended_at'] == null
          ? null
          : DateTime.parse(json['ended_at'] as String),
    );
  }
}