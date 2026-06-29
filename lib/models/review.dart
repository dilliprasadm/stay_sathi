/// Represents a user review for an accommodation listing.
///
/// Reviews contain a rating, comment text, and metadata about the author.
class Review {
  /// Unique identifier for this review.
  final String id;

  /// ID of the accommodation being reviewed.
  final String accommodationId;

  /// ID of the user who wrote this review, if authenticated.
  final String? userId;

  /// Display name of the reviewer.
  final String username;

  /// Optional URL to the reviewer's profile image.
  final String? userImageUrl;

  /// Numeric rating on a 1.0–5.0 scale.
  final double rating;

  /// Text content of the review.
  final String comment;

  /// Timestamp when the review was created.
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.accommodationId,
    this.userId,
    required this.username,
    this.userImageUrl,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Review copyWith({
    String? id,
    String? accommodationId,
    String? userId,
    String? username,
    String? userImageUrl,
    double? rating,
    String? comment,
    DateTime? createdAt,
  }) {
    return Review(
      id: id ?? this.id,
      accommodationId: accommodationId ?? this.accommodationId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userImageUrl: userImageUrl ?? this.userImageUrl,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      accommodationId: json['accommodationId'] as String,
      userId: json['userId'] as String?,
      username: json['username'] as String,
      userImageUrl: json['userImageUrl'] as String?,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accommodationId': accommodationId,
      'userId': userId,
      'username': username,
      'userImageUrl': userImageUrl,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Review &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          accommodationId == other.accommodationId &&
          rating == other.rating;

  @override
  int get hashCode => Object.hash(id, accommodationId, rating);

  @override
  String toString() =>
      'Review(id: $id, accommodationId: $accommodationId, rating: $rating)';
}
