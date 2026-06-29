/// Represents a user's geographic location obtained from GPS and reverse geocoding.
///
/// This model is used by the Location module to pass geocoded results
/// between the service layer and the presentation layer.
class UserLocation {
  /// Latitude coordinate in decimal degrees.
  final double latitude;

  /// Longitude coordinate in decimal degrees.
  final double longitude;

  /// City or locality name (e.g. "Tirupati").
  final String city;

  /// State or administrative area name (e.g. "Andhra Pradesh").
  final String state;

  /// Country name (e.g. "India").
  final String country;

  /// Postal or ZIP code, if available.
  final String? postalCode;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.country,
    this.postalCode,
  });

  UserLocation copyWith({
    double? latitude,
    double? longitude,
    String? city,
    String? state,
    String? country,
    String? postalCode,
  }) {
    return UserLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
    );
  }

  factory UserLocation.fromJson(Map<String, dynamic> json) {
    return UserLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      city: json['city'] as String,
      state: json['state'] as String,
      country: json['country'] as String,
      postalCode: json['postalCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
    };
  }

  /// Returns a formatted display string (e.g. "Tirupati, Andhra Pradesh").
  String get displayName => '$city, $state';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserLocation &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          city == other.city &&
          state == other.state &&
          country == other.country &&
          postalCode == other.postalCode;

  @override
  int get hashCode => Object.hash(
        latitude,
        longitude,
        city,
        state,
        country,
        postalCode,
      );

  @override
  String toString() => '$city, $state, $country ($latitude, $longitude)';
}
