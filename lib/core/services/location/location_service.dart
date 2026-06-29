import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart' hide LocationServiceDisabledException;

import 'package:stay_sathi/models/user_location.dart';
import 'location_exceptions.dart';

/// Service wrapper around Geolocator and Geocoding APIs.
/// Provides native location permissions checks, coordinate fetching,
/// and reverse geocoding to retrieve user address details.
class LocationService {
  const LocationService();

  /// Checks if location services are enabled on the device, requests permissions if needed,
  /// retrieves the current GPS coordinates, and reverse-geocodes them to a [UserLocation].
  ///
  /// Throws [LocationServiceDisabledException] if GPS is disabled.
  /// Throws [LocationPermissionDeniedException] if user denies permissions.
  /// Throws [LocationPermissionPermanentlyDeniedException] if permissions are permanently denied.
  /// Throws [LocationGeocodingException] if reverse geocoding fails.
  Future<UserLocation> getCurrentLocation() async {
    // 1. Check if location services are enabled
    final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      throw const LocationServiceDisabledException();
    }

    // 2. Check and request permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionDeniedException();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }

    // 3. Fetch GPS position coordinates
    final Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );

    // 4. Reverse geocode the coordinates to locality and state
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        
        final city = place.locality?.isNotEmpty == true 
            ? place.locality! 
            : (place.subLocality?.isNotEmpty == true ? place.subLocality! : 'Unknown City');
            
        final state = place.administrativeArea?.isNotEmpty == true 
            ? place.administrativeArea! 
            : 'Unknown State';
            
        final country = place.country?.isNotEmpty == true 
            ? place.country! 
            : 'Unknown Country';

        return UserLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          city: city,
          state: state,
          country: country,
          postalCode: place.postalCode,
        );
      }
    } catch (_) {
      // Return coordinates with basic labels if geocoding fails
      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        city: 'Current Location',
        state: '',
        country: '',
      );
    }

    throw const LocationGeocodingException();
  }

  /// Hook for future caching integration (e.g. using SharedPreferences).
  ///
  /// Currently returns null, but UI and providers will call it to attempt immediate restore.
  Future<UserLocation?> getCachedLocation() async {
    // TODO: Integrate SharedPreferences caching here in V2
    return null;
  }

  /// Hook for saving successful locations to cache in the future.
  Future<void> cacheLocation(UserLocation location) async {
    // TODO: Write to SharedPreferences caching here in V2
  }
}
