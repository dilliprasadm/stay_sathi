import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../models/accommodation.dart';

/// Notifier that manages the active set of saved accommodation IDs reactively.
/// Powers instant UI updates across Home, Explore, Saved, and Details screens.
class SavedIdsNotifier extends StateNotifier<Set<String>> {
  final AccommodationRepository _repository;

  SavedIdsNotifier(this._repository) : super({}) {
    loadSavedIds();
  }

  /// Initial load of currently saved accommodation IDs from repository.
  Future<void> loadSavedIds() async {
    try {
      final list = await _repository.getSavedAccommodations();
      state = list.map((a) => a.id).toSet();
    } catch (_) {
      // Graceful fallback on init errors
    }
  }

  /// Toggles bookmark state for an accommodation and updates the reactive set.
  Future<void> toggleSave(String id) async {
    try {
      await _repository.toggleSaveAccommodation(id);
      
      // Update local state reactively
      if (state.contains(id)) {
        state = {...state}..remove(id);
      } else {
        state = {...state}..add(id);
      }
    } catch (_) {
      // Graceful fallback
    }
  }
  
  /// Explicitly removes a saved accommodation bookmark.
  Future<void> removeSave(String id) async {
    if (state.contains(id)) {
      await toggleSave(id);
    }
  }
}

/// Global provider for saved IDs set state.
final savedIdsProvider = StateNotifierProvider<SavedIdsNotifier, Set<String>>((ref) {
  final repo = ref.watch(accommodationRepositoryProvider);
  return SavedIdsNotifier(repo);
});

/// Future provider for retrieving the detailed list of saved accommodations.
/// Re-evaluates automatically whenever [savedIdsProvider] notifies of changes.
final savedAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  ref.watch(savedIdsProvider); // Establishes reactive dependency
  final repository = ref.watch(accommodationRepositoryProvider);
  return repository.getSavedAccommodations();
});

/// Synchronous provider to check bookmark status for a specific accommodation.
final isAccommodationSavedProvider = Provider.family<bool, String>((ref, id) {
  final savedIds = ref.watch(savedIdsProvider);
  return savedIds.contains(id);
});
