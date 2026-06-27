import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../models/accommodation.dart';

class SearchFilters {
  final String query;
  final String? categoryId;
  final double? maxPrice;
  final bool onlyVerified;

  const SearchFilters({
    this.query = '',
    this.categoryId,
    this.maxPrice,
    this.onlyVerified = false,
  });

  SearchFilters copyWith({
    String? query,
    String? categoryId,
    double? maxPrice,
    bool? onlyVerified,
  }) {
    return SearchFilters(
      query: query ?? this.query,
      categoryId: categoryId ?? this.categoryId,
      maxPrice: maxPrice ?? this.maxPrice,
      onlyVerified: onlyVerified ?? this.onlyVerified,
    );
  }
}

class SearchFiltersNotifier extends StateNotifier<SearchFilters> {
  SearchFiltersNotifier() : super(const SearchFilters());

  void setQuery(String query) => state = state.copyWith(query: query);
  void setCategory(String? categoryId) => state = state.copyWith(categoryId: categoryId);
  void setMaxPrice(double? price) => state = state.copyWith(maxPrice: price);
  void toggleVerified() => state = state.copyWith(onlyVerified: !state.onlyVerified);
  void reset() => state = const SearchFilters();
}

final searchFiltersProvider = StateNotifierProvider<SearchFiltersNotifier, SearchFilters>((ref) {
  return SearchFiltersNotifier();
});

// Results provider taking route arguments
final searchResultsProvider = FutureProvider.family<List<Accommodation>, SearchFilters>((ref, filters) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  return repository.searchAccommodations(
    query: filters.query,
    categoryId: filters.categoryId,
    maxPrice: filters.maxPrice,
    onlyVerified: filters.onlyVerified,
  );
});
