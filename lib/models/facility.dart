class Facility {
  final String id;
  final String name;
  final String iconName; // Maps to a Material Icon name or Svg path

  const Facility({
    required this.id,
    required this.name,
    required this.iconName,
  });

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
}
