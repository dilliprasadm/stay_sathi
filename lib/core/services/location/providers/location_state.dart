import 'package:stay_sathi/models/user_location.dart';

/// Represents the immutable UI state of the Location module.
class LocationState {
  /// Whether location coordinates or reverse-geocoding is currently fetching.
  final bool isLoading;

  /// The successfully resolved physical location coordinates and name details.
  final UserLocation? location;

  /// Error message detail if the user or device disables/denies GPS operations.
  final String? errorMessage;

  const LocationState({
    required this.isLoading,
    this.location,
    this.errorMessage,
  });

  /// Initial state on app startup. No request has run.
  factory LocationState.initial() => const LocationState(
        isLoading: false,
        location: null,
        errorMessage: null,
      );

  /// State when actively polling location sensors.
  factory LocationState.loading() => const LocationState(
        isLoading: true,
        location: null,
        errorMessage: null,
      );

  /// State on successful geocoding resolution.
  factory LocationState.success(UserLocation location) => LocationState(
        isLoading: false,
        location: location,
        errorMessage: null,
      );

  /// State on encountering a disabled setting or permission rejection.
  factory LocationState.error(String message) => LocationState(
        isLoading: false,
        location: null,
        errorMessage: message,
      );

  LocationState copyWith({
    bool? isLoading,
    UserLocation? location,
    String? errorMessage,
  }) {
    return LocationState(
      isLoading: isLoading ?? this.isLoading,
      location: location ?? this.location,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationState &&
          runtimeType == other.runtimeType &&
          isLoading == other.isLoading &&
          location == other.location &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(isLoading, location, errorMessage);

  @override
  String toString() =>
      'LocationState(isLoading: $isLoading, location: $location, errorMessage: $errorMessage)';
}
