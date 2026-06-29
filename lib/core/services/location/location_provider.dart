import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'location_service.dart';

class LocationState {
  final bool isLoading;
  final UserLocation? location;
  final String? city;
  final String? error;

  const LocationState({
    required this.isLoading,
    this.location,
    this.city,
    this.error,
  });

  factory LocationState.initial() => const LocationState(
        isLoading: false,
        location: null,
        city: null,
        error: null,
      );

  factory LocationState.loading() => const LocationState(
        isLoading: true,
        location: null,
        city: null,
        error: null,
      );

  factory LocationState.success(UserLocation location) => LocationState(
        isLoading: false,
        location: location,
        city: location.city,
        error: null,
      );

  factory LocationState.error(String errorMessage) => LocationState(
        isLoading: false,
        location: null,
        city: null,
        error: errorMessage,
      );

  @override
  String toString() {
    return 'LocationState(isLoading: $isLoading, city: $city, error: $error, location: $location)';
  }
}

final locationServiceProvider = Provider<LocationService>((ref) {
  return const LocationService();
});

class LocationNotifier extends StateNotifier<LocationState> {
  final LocationService _locationService;

  LocationNotifier(this._locationService) : super(LocationState.initial());

  /// Attempts to fetch the user's current GPS location and geocode it.
  Future<void> fetchLocation() async {
    state = LocationState.loading();
    try {
      final userLocation = await _locationService.getCurrentLocation();
      state = LocationState.success(userLocation);
    } on LocationServiceDisabledException catch (e) {
      state = LocationState.error(e.toString());
    } on LocationPermissionDeniedException catch (e) {
      state = LocationState.error(e.toString());
    } on LocationPermissionPermanentlyDeniedException catch (e) {
      state = LocationState.error(e.toString());
    } catch (e) {
      state = LocationState.error('An unexpected error occurred while fetching location.');
    }
  }

  /// Manually resets location to clean/initial state.
  void reset() {
    state = LocationState.initial();
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  final service = ref.watch(locationServiceProvider);
  return LocationNotifier(service);
});
