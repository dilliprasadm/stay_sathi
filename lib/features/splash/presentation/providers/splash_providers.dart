import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/location/providers/location_provider.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../data/repositories/category_repository.dart';

/// Provider responsible for preloading app-wide settings, categories,
/// saved accommodations, and triggering cached location restoration on startup.
final appInitializationProvider = FutureProvider<void>((ref) async {
  // 1. Restores the cached location and triggers silent background refresh
  try {
    // Accessing the notifier triggers the constructor which restores cached state
    ref.read(locationProvider.notifier);
  } catch (_) {
    // Graceful fallback for location errors
  }

  // 2. Preload accommodation categories
  try {
    await ref.read(categoryRepositoryProvider).getCategories();
  } catch (_) {
    // Graceful fallback - prevent startup lock on network errors
  }

  // 3. Preload saved accommodation favorites list
  try {
    await ref.read(accommodationRepositoryProvider).getSavedAccommodations();
  } catch (_) {
    // Graceful fallback
  }

  // 4. Branding delay to allow the logo animation to render clearly
  await Future.delayed(const Duration(milliseconds: 1500));
});
