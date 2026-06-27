import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/review.dart';

abstract class ReviewRepository {
  Future<List<Review>> getReviewsForAccommodation(String accommodationId);
  Future<Review> addReview({
    required String accommodationId,
    required String username,
    required double rating,
    required String comment,
  });
}

class MockReviewRepository implements ReviewRepository {
  final List<Review> _reviews = [
    Review(
      id: '101',
      accommodationId: '1',
      username: 'Ramesh Kumar',
      rating: 5.0,
      comment: 'Extremely clean place. Best part is that it is very close to the temple. Standard lockers are available too.',
      date: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Review(
      id: '102',
      accommodationId: '1',
      username: 'Anjali Sharma',
      rating: 4.0,
      comment: 'Rooms are good and prices are very low. Keep in mind that you must check in before 10 PM to get blankets easily.',
      date: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Review(
      id: '103',
      accommodationId: '2',
      username: 'David Miller',
      rating: 5.0,
      comment: 'Spiritual haven! Peaceful stay with excellent yoga classes. Highly recommend attending the morning Ganga Aarti.',
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Review(
      id: '104',
      accommodationId: '2',
      username: 'Suresh Raina',
      rating: 4.5,
      comment: 'Wonderful atmosphere, clean simple food. Perfect place if you want to detach from the busy city life.',
      date: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Review(
      id: '105',
      accommodationId: '3',
      username: 'Gurpreet Singh',
      rating: 5.0,
      comment: 'Incredible hospitality! Free clean dormitory and access to the Langar. Best community services run here.',
      date: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Review(
      id: '106',
      accommodationId: '4',
      username: 'Vikram Seth',
      rating: 3.5,
      comment: 'The location is excellent, right near the Ghats. However, rooms are a bit small for the price.',
      date: DateTime.now().subtract(const Duration(days: 12)),
    ),
  ];

  @override
  Future<List<Review>> getReviewsForAccommodation(String accommodationId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _reviews.where((r) => r.accommodationId == accommodationId).toList();
  }

  @override
  Future<Review> addReview({
    required String accommodationId,
    required String username,
    required double rating,
    required String comment,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final review = Review(
      id: (_reviews.length + 101).toString(),
      accommodationId: accommodationId,
      username: username,
      rating: rating,
      comment: comment,
      date: DateTime.now(),
    );
    _reviews.insert(0, review);
    return review;
  }
}

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return MockReviewRepository();
});
