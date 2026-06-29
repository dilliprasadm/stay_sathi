import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/location/providers/location_provider.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../data/repositories/category_repository.dart';
import '../../../../models/accommodation.dart';
import '../../../../models/category.dart';

/// Provider for preloading categories list.
final homeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getCategories();
});

/// Provider for featured accommodations.
final homeFeaturedAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  final all = await repository.getAccommodations();
  return all.where((a) => a.featured).toList();
});

/// Provider for recently added accommodations, sorted by lastUpdated date descending.
final homeRecentlyAddedAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  final all = await repository.getAccommodations();
  
  // Sort by lastUpdated descending (handle null dates by placing them last)
  final sorted = List<Accommodation>.from(all)
    ..sort((a, b) {
      if (a.lastUpdated == null) return 1;
      if (b.lastUpdated == null) return -1;
      return b.lastUpdated!.compareTo(a.lastUpdated!);
    });
  return sorted;
});

/// Provider for popular accommodations sorted by relevance/distance if location is active.
final homePopularNearYouProvider = FutureProvider<List<Accommodation>?>((ref) async {
  final locationState = ref.watch(locationProvider);
  final userLoc = locationState.location;

  // If user location is not resolved/granted yet, return null to prompt empty state card
  if (userLoc == null) {
    return null;
  }

  final repository = ref.watch(accommodationRepositoryProvider);
  final all = await repository.getAccommodations();

  // Sort: Stays in the same city first, then same state, then others
  final sorted = List<Accommodation>.from(all)
    ..sort((a, b) {
      final aCityMatch = a.city.toLowerCase() == userLoc.city.toLowerCase();
      final bCityMatch = b.city.toLowerCase() == userLoc.city.toLowerCase();
      if (aCityMatch && !bCityMatch) return -1;
      if (!aCityMatch && bCityMatch) return 1;

      final aStateMatch = a.state.toLowerCase() == userLoc.state.toLowerCase();
      final bStateMatch = b.state.toLowerCase() == userLoc.state.toLowerCase();
      if (aStateMatch && !bStateMatch) return -1;
      if (!aStateMatch && bStateMatch) return 1;

      return 0;
    });

  return sorted;
});
