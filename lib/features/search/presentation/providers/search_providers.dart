import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../data/repositories/recent_searches_repository.dart';
import '../../../../models/accommodation.dart';
import '../../../../models/search_criteria.dart';

/// Notifier to manage temporary SearchCriteria state for the filter/search screen inputs.
class SearchCriteriaNotifier extends StateNotifier<SearchCriteria> {
  SearchCriteriaNotifier() : super(const SearchCriteria());

  void setQuery(String query) => state = state.copyWith(query: query);
  void setCity(String? city) => state = state.copyWith(city: city);
  void setCategory(String? categoryId) => state = state.copyWith(categoryId: categoryId);
  void setMaxPrice(double? price) => state = state.copyWith(maxPrice: price);
  void toggleVerified() => state = state.copyWith(verifiedOnly: !state.verifiedOnly);
  void toggleFreeOnly() => state = state.copyWith(freeOnly: !state.freeOnly);
  void reset() => state = const SearchCriteria();
  
  /// Applies a fully constructed criteria object
  void apply(SearchCriteria criteria) => state = criteria;
}

/// Global provider for temporary criteria input state (used by Search and Filter screens).
final searchCriteriaProvider = StateNotifierProvider<SearchCriteriaNotifier, SearchCriteria>((ref) {
  return SearchCriteriaNotifier();
});

/// Reactive provider for the active search results criteria.
/// Placed in a family provider so each search results screen instance maintains its own filters.
final activeSearchCriteriaProvider = StateProvider.family<SearchCriteria, SearchCriteria>((ref, initialCriteria) {
  return initialCriteria;
});

/// Reactive provider to retrieve search results matching the active criteria.
final searchResultsProvider = FutureProvider.family<List<Accommodation>, SearchCriteria>((ref, criteria) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  
  // Fetch accommodations
  var list = await repository.searchAccommodations(
    query: criteria.query.isNotEmpty ? criteria.query : criteria.city,
    categoryId: criteria.categoryId,
    maxPrice: criteria.freeOnly ? 0.0 : criteria.maxPrice,
    onlyVerified: criteria.verifiedOnly,
  );

  // Apply freeOnly filter if price was not mapped directly by searchAccommodations
  if (criteria.freeOnly) {
    list = list.where((item) => item.isFree || item.price == 0.0).toList();
  }

  return list;
});

/// Notifier to manage loading, adding, and clearing recent searches.
class RecentSearchesNotifier extends StateNotifier<AsyncValue<List<String>>> {
  final RecentSearchesRepository _repository;

  RecentSearchesNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final list = await _repository.getRecentSearches();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addQuery(String query) async {
    await _repository.addSearchQuery(query);
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await _repository.clearRecentSearches();
    await loadHistory();
  }
}

/// Global provider for reactive recent searches history list.
final recentSearchesProvider = StateNotifierProvider<RecentSearchesNotifier, AsyncValue<List<String>>>((ref) {
  final repo = ref.watch(recentSearchesRepositoryProvider);
  return RecentSearchesNotifier(repo);
});
