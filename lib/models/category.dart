/// Represents an accommodation category such as Dharamshalas, Ashrams, or Hostels.
///
/// Categories are used for filtering and organizing accommodation listings.
class Category {
  /// Unique identifier for the category.
  final String id;

  /// Human-readable title (e.g. "Dharamshalas", "Ashrams").
  final String title;

  /// Icon identifier used for UI rendering (maps to a Material Icon name or asset path).
  final String iconName;

  /// Brief description of what this category represents.
  final String description;

  const Category({
    required this.id,
    required this.title,
    required this.iconName,
    required this.description,
  });

  Category copyWith({
    String? id,
    String? title,
    String? iconName,
    String? description,
  }) {
    return Category(
      id: id ?? this.id,
      title: title ?? this.title,
      iconName: iconName ?? this.iconName,
      description: description ?? this.description,
    );
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      title: json['title'] as String,
      iconName: json['iconName'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'iconName': iconName,
      'description': description,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          iconName == other.iconName &&
          description == other.description;

  @override
  int get hashCode => Object.hash(id, title, iconName, description);

  @override
  String toString() => 'Category(id: $id, title: $title)';
}
