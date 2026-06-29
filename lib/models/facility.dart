/// Represents a facility or amenity available at an accommodation.
///
/// Examples include WiFi, parking, meals, hot water, and AC.
class Facility {
  /// Unique identifier for this facility.
  final String id;

  /// Human-readable display name (e.g. "WiFi", "Parking").
  final String name;

  /// Icon identifier used for UI rendering (maps to a Material Icon name).
  final String iconName;

  const Facility({
    required this.id,
    required this.name,
    required this.iconName,
  });

  Facility copyWith({
    String? id,
    String? name,
    String? iconName,
  }) {
    return Facility(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
    );
  }

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['iconName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconName': iconName,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Facility &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          iconName == other.iconName;

  @override
  int get hashCode => Object.hash(id, name, iconName);

  @override
  String toString() => 'Facility(id: $id, name: $name)';
}
