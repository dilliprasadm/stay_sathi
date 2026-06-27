class Review {
  final String id;
  final String accommodationId;
  final String username;
  final double rating;
  final String comment;
  final DateTime date;

  const Review({
    required this.id,
    required this.accommodationId,
    required this.username,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      accommodationId: json['accommodationId'] as String,
      username: json['username'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accommodationId': accommodationId,
      'username': username,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
    };
  }
}
