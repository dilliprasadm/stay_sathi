import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../models/accommodation.dart';

final mapCategoryFilterProvider = StateProvider<String?>((ref) => 'ashrams'); // Default filtered by Ashrams on map as per design

final mapAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  final category = ref.watch(mapCategoryFilterProvider);
  
  if (category != null) {
    return repository.searchAccommodations(categoryId: category);
  }
  return repository.getAccommodations();
});

final selectedMapAccommodationProvider = StateProvider<Accommodation?>((ref) => null);
