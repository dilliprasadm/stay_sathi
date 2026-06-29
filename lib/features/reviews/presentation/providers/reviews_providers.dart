import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories/review_repository.dart';
import '../../../../models/review.dart';

/// Provider for loading the reviews list for a given accommodation ID.
/// Prepared for future infinite scroll integration.
final reviewsProvider = FutureProvider.family<List<Review>, String>((ref, id) async {
  final repository = ref.watch(reviewRepositoryProvider);
  return repository.getReviewsForAccommodation(id);
});
