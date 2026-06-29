/// Represents a user-submitted report about incorrect or outdated
/// accommodation information.
///
/// Reports go through a lifecycle from submission to resolution:
/// `pending` → `resolved` or `dismissed`.
class Report {
  /// Unique identifier for this report.
  final String id;

  /// ID of the accommodation being reported.
  final String accommodationId;

  /// Name of the accommodation for display purposes.
  final String accommodationName;

  /// ID of the user who submitted the report, if authenticated.
  final String? reportedBy;

  /// Reason category for the report (e.g. "Wrong Phone Number", "Closed Permanently").
  final String reason;

  /// Detailed description of the issue.
  final String description;

  /// Current status of the report: "pending", "resolved", or "dismissed".
  final String status;

  /// Timestamp when the report was created.
  final DateTime createdAt;

  /// Timestamp when the report was resolved or dismissed, if applicable.
  final DateTime? resolvedAt;

  const Report({
    required this.id,
    required this.accommodationId,
    required this.accommodationName,
    this.reportedBy,
    required this.reason,
    required this.description,
    this.status = 'pending',
    required this.createdAt,
    this.resolvedAt,
  });

  Report copyWith({
    String? id,
    String? accommodationId,
    String? accommodationName,
    String? reportedBy,
    String? reason,
    String? description,
    String? status,
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) {
    return Report(
      id: id ?? this.id,
      accommodationId: accommodationId ?? this.accommodationId,
      accommodationName: accommodationName ?? this.accommodationName,
      reportedBy: reportedBy ?? this.reportedBy,
      reason: reason ?? this.reason,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'] as String,
      accommodationId: json['accommodationId'] as String,
      accommodationName: json['accommodationName'] as String,
      reportedBy: json['reportedBy'] as String?,
      reason: json['reason'] as String,
      description: json['description'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['createdAt'] as String),
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accommodationId': accommodationId,
      'accommodationName': accommodationName,
      'reportedBy': reportedBy,
      'reason': reason,
      'description': description,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
    };
  }

  /// Whether this report is still awaiting review.
  bool get isPending => status == 'pending';

  /// Whether this report has been resolved.
  bool get isResolved => status == 'resolved';

  /// Whether this report has been dismissed.
  bool get isDismissed => status == 'dismissed';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Report &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          accommodationId == other.accommodationId &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, accommodationId, status);

  @override
  String toString() =>
      'Report(id: $id, accommodationId: $accommodationId, reason: $reason, status: $status)';
}
