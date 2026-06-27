class Category {
  final String id;
  final String title;
  final String iconPath; // SVG icon or similar
  final String description;

  const Category({
    required this.id,
    required this.title,
    required this.iconPath,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      title: json['title'] as String,
      iconPath: json['iconPath'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'iconPath': iconPath,
      'description': description,
    };
  }
}
