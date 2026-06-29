import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../location_service.dart';
import 'location_state.dart';

/// Provider exposing the [LocationService] instance.
final locationServiceProvider = Provider<LocationService>((ref) {
  return const LocationService();
});

/// Notifier managing the current location state and permission/service request flows.
class LocationNotifier extends StateNotifier<LocationState> {
  final LocationService _locationService;

  LocationNotifier(this._locationService) : super(LocationState.initial()) {
    _tryRestoreCachedLocation();
  }

  /// Attempts to restore the last cached location on app launch.
  /// If a cached location is restored, it triggers a silent GPS check in the background.
  Future<void> _tryRestoreCachedLocation() async {
    final cached = await _locationService.getCachedLocation();
    if (cached != null) {
      // Show cached location immediately
      state = LocationState.success(cached);
      
      // Refresh location silently in the background
      _refreshLocationSilently();
    }
  }

  /// Refreshes the user's location, requesting permissions if necessary, and updates state.
  /// Used for user-initiated triggers (e.g. clicking "Use Current Location").
  Future<void> refreshLocation() async {
    state = LocationState.loading();
    try {
      final newLocation = await _locationService.getCurrentLocation();
      await _locationService.cacheLocation(newLocation);
      state = LocationState.success(newLocation);
    } catch (e) {
      state = LocationState.error(e.toString());
    }
  }

  /// Background helper that updates the location without displaying a loading spinner.
  /// It only changes the state if the city/state location actually changes.
  Future<void> _refreshLocationSilently() async {
    try {
      final newLocation = await _locationService.getCurrentLocation();
      final current = state.location;
      
      if (current == null ||
          current.city != newLocation.city ||
          current.state != newLocation.state) {
        await _locationService.cacheLocation(newLocation);
        state = LocationState.success(newLocation);
      }
    } catch (_) {
      // Silent refresh errors are ignored to prevent overriding the restored cached state.
    }
  }

  /// Manually clears location state.
  void clear() {
    state = LocationState.initial();
  }
}

/// Global provider for state managed by [LocationNotifier].
final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  final service = ref.watch(locationServiceProvider);
  return LocationNotifier(service);
});
