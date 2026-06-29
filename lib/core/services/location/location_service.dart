import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class UserLocation {
  final double latitude;
  final double longitude;
  final String city;
  final String state;
  final String country;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.country,
  });

  @override
  String toString() => '$city, $state, $country ($latitude, $longitude)';
}

class LocationService {
  const LocationService();

  /// Checks settings, requests permission, retrieves coordinates, and reverse-geocodes to an address.
  Future<UserLocation> getCurrentLocation() async {
    // 1. Check if location services are enabled
    final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      throw const LocationServiceDisabledException();
    }

    // 2. Check and request permission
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

    // 3. Retrieve current coordinates
    final Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );

    // 4. Reverse geocode the coordinates
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        
        // Locality is typically the city (e.g. "Rishikesh"). Fallback to subLocality or administrativeArea if empty.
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
        );
      }
    } catch (_) {
      // If reverse geocoding fails, return location with default names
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
}

// Custom Exceptions
class LocationServiceDisabledException implements Exception {
  const LocationServiceDisabledException();
  @override
  String toString() => 'Location services are disabled in system settings.';
}

class LocationPermissionDeniedException implements Exception {
  const LocationPermissionDeniedException();
  @override
  String toString() => 'Location permission was denied by the user.';
}

class LocationPermissionPermanentlyDeniedException implements Exception {
  const LocationPermissionPermanentlyDeniedException();
  @override
  String toString() => 'Location permissions are permanently denied. Please enable them in settings.';
}

class LocationGeocodingException implements Exception {
  const LocationGeocodingException();
  @override
  String toString() => 'Failed to resolve coordinates to a physical address.';
}
