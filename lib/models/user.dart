/// Represents an authenticated or guest user within the StaySathi application.
///
/// Contains basic profile details and role information.
/// This model is backend-ready and independent of any Flutter UI imports.
class User {
  /// Unique user identifier.
  final String id;

  /// Display name of the user.
  final String name;

  /// User's email address.
  final String email;

  /// Optional URL to the user's profile image.
  final String? profileImageUrl;

  /// Optional phone number for the user.
  final String? phone;

  /// Whether this user has administrative privileges.
  final bool isAdmin;

  /// Timestamp when the user account was created.
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl,
    this.phone,
    this.isAdmin = false,
    this.createdAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImageUrl,
    String? phone,
    bool? isAdmin,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      phone: phone ?? this.phone,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      phone: json['phone'] as String?,
      isAdmin: json['isAdmin'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'phone': phone,
      'isAdmin': isAdmin,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          profileImageUrl == other.profileImageUrl &&
          phone == other.phone &&
          isAdmin == other.isAdmin &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        email,
        profileImageUrl,
        phone,
        isAdmin,
        createdAt,
      );

  @override
  String toString() => 'User(id: $id, name: $name, email: $email, isAdmin: $isAdmin)';
}
