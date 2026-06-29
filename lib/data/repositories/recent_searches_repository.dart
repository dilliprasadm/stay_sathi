import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstract interface for managing and persisting recent user search queries.
abstract class RecentSearchesRepository {
  /// Fetches a list of recent search queries.
  Future<List<String>> getRecentSearches();

  /// Adds a new search query to the top of the history.
  Future<void> addSearchQuery(String query);

  /// Clears all recorded search history.
  Future<void> clearRecentSearches();
}

/// Mock implementation of [RecentSearchesRepository] for Version 1.0.0.
/// Designed to be replaced with SharedPreferences/SQLite persistence in the future.
class MockRecentSearchesRepository implements RecentSearchesRepository {
  final List<String> _history = [
    'Sri Venkateswara',
    'Rishikesh ashram',
    'Free rooms Tirupati',
    'Amritsar stay',
  ];

  @override
  Future<List<String>> getRecentSearches() async {
    // Simulate slight local fetch latency
    await Future.delayed(const Duration(milliseconds: 100));
    return List.unmodifiable(_history);
  }

  @override
  Future<void> addSearchQuery(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;
    
    _history.remove(cleanQuery);
    _history.insert(0, cleanQuery);
  }

  @override
  Future<void> clearRecentSearches() async {
    _history.clear();
  }
}

/// Global provider for [RecentSearchesRepository].
final recentSearchesRepositoryProvider = Provider<RecentSearchesRepository>((ref) {
  return MockRecentSearchesRepository();
});
