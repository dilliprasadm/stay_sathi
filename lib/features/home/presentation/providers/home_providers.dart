import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../data/repositories/category_repository.dart';
import '../../../../models/accommodation.dart';
import '../../../../models/category.dart';

final selectedCategoryIdProvider = StateProvider<String?>((ref) => null);

final homeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getCategories();
});

final homeAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
  
  if (selectedCategoryId != null) {
    return repository.searchAccommodations(categoryId: selectedCategoryId);
  }
  return repository.getAccommodations();
});
