import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../data/repositories/review_repository.dart';
import '../../../../models/accommodation.dart';
import '../../../../models/review.dart';
import '../../../saved/presentation/providers/saved_providers.dart';

final placeDetailsProvider = FutureProvider.family<Accommodation?, String>((ref, id) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  return repository.getAccommodationById(id);
});

final placeReviewsProvider = FutureProvider.family<List<Review>, String>((ref, id) async {
  final repository = ref.watch(reviewRepositoryProvider);
  return repository.getReviewsForAccommodation(id);
});

/// Reactive FutureProvider that listens to [savedIdsProvider] to update bookmark state instantly.
final isSavedProvider = FutureProvider.family<bool, String>((ref, id) async {
  final savedIds = ref.watch(savedIdsProvider);
  return savedIds.contains(id);
});
