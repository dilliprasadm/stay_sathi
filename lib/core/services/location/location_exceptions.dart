/// Exception thrown when device-wide location services are disabled in system settings.
class LocationServiceDisabledException implements Exception {
  const LocationServiceDisabledException();

  @override
  String toString() => 'Location services are disabled in system settings.';
}

/// Exception thrown when the user denies location permissions.
class LocationPermissionDeniedException implements Exception {
  const LocationPermissionDeniedException();

  @override
  String toString() => 'Location permission was denied by the user.';
}

/// Exception thrown when the user permanently denies location permissions.
/// In this state, the app cannot prompt for permissions again and the user must go to settings.
class LocationPermissionPermanentlyDeniedException implements Exception {
  const LocationPermissionPermanentlyDeniedException();

  @override
  String toString() => 'Location permissions are permanently denied. Please enable them in settings.';
}

/// Exception thrown when coordinates cannot be geocoded to a physical address.
class LocationGeocodingException implements Exception {
  const LocationGeocodingException();

  @override
  String toString() => 'Failed to resolve coordinates to a physical address.';
}
