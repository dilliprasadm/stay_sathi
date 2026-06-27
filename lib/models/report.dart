class Report {
  final String id;
  final String accommodationId;
  final String accommodationName;
  final String reportReason; // e.g. "Wrong Phone Number", "Closed Permanently", "Incorrect Prices"
  final String description;
  final String status; // "PENDING", "RESOLVED", "DISMISSED"
  final DateTime createdAt;

  const Report({
    required this.id,
    required this.accommodationId,
    required this.accommodationName,
    required this.reportReason,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  Report copyWith({
    String? id,
    String? accommodationId,
    String? accommodationName,
    String? reportReason,
    String? description,
    String? status,
    DateTime? createdAt,
  }) {
    return Report(
      id: id ?? this.id,
      accommodationId: accommodationId ?? this.accommodationId,
      accommodationName: accommodationName ?? this.accommodationName,
      reportReason: reportReason ?? this.reportReason,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'] as String,
      accommodationId: json['accommodationId'] as String,
      accommodationName: json['accommodationName'] as String,
      reportReason: json['reportReason'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accommodationId': accommodationId,
      'accommodationName': accommodationName,
      'reportReason': reportReason,
      'description': description,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
