import 'facility.dart';

/// Represents a pilgrim accommodation listing in the StaySathi platform.
///
/// This model covers all fields required for rendering listings,
/// search results, place details, and admin management views.
/// Designed to be backend-ready for future API integration.
class Accommodation {
  /// Unique identifier for this accommodation.
  final String id;

  /// Display title of the accommodation (e.g. "Parmarth Niketan Ashram").
  final String title;

  /// Category identifier this accommodation belongs to (e.g. "ashrams", "dharamshalas").
  final String categoryId;

  /// Detailed description of the accommodation.
  final String description;

  /// List of image URLs for the accommodation gallery.
  final List<String> images;

  /// Full street address.
  final String address;

  /// City or locality (e.g. "Rishikesh").
  final String city;

  /// State or administrative region (e.g. "Uttarakhand").
  final String state;

  /// Latitude coordinate for map display, if available.
  final double? latitude;

  /// Longitude coordinate for map display, if available.
  final double? longitude;

  /// Name of the primary contact person.
  final String? contactName;

  /// Phone number for contact or bookings.
  final String contactPhone;

  /// Price per night in INR. A value of 0.0 indicates a free stay.
  final double price;

  /// Whether this accommodation offers free stays.
  final bool isFree;

  /// Opening time as a formatted string (e.g. "6:00 AM").
  final String? openingTime;

  /// Closing time as a formatted string (e.g. "10:00 PM").
  final String? closingTime;

  /// List of facilities/amenities available.
  final List<Facility> facilities;

  /// Average user rating on a 0.0–5.0 scale.
  final double rating;

  /// Total number of reviews received.
  final int reviewCount;

  /// Whether this listing has been verified by the StaySathi team.
  final bool verified;

  /// Whether this listing is featured/promoted on the home screen.
  final bool featured;

  /// Timestamp when this listing was last updated.
  final DateTime? lastUpdated;

  /// House rules or guidelines for guests.
  final List<String> rules;

  const Accommodation({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.description,
    required this.images,
    required this.address,
    required this.city,
    required this.state,
    this.latitude,
    this.longitude,
    this.contactName,
    required this.contactPhone,
    required this.price,
    required this.isFree,
    this.openingTime,
    this.closingTime,
    required this.facilities,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.verified = false,
    this.featured = false,
    this.lastUpdated,
    this.rules = const [],
  });

  Accommodation copyWith({
    String? id,
    String? title,
    String? categoryId,
    String? description,
    List<String>? images,
    String? address,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
    String? contactName,
    String? contactPhone,
    double? price,
    bool? isFree,
    String? openingTime,
    String? closingTime,
    List<Facility>? facilities,
    double? rating,
    int? reviewCount,
    bool? verified,
    bool? featured,
    DateTime? lastUpdated,
    List<String>? rules,
  }) {
    return Accommodation(
      id: id ?? this.id,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      images: images ?? this.images,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      price: price ?? this.price,
      isFree: isFree ?? this.isFree,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      facilities: facilities ?? this.facilities,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      verified: verified ?? this.verified,
      featured: featured ?? this.featured,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rules: rules ?? this.rules,
    );
  }

  factory Accommodation.fromJson(Map<String, dynamic> json) {
    return Accommodation(
      id: json['id'] as String,
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      description: json['description'] as String,
      images: List<String>.from(json['images'] as List),
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      contactName: json['contactName'] as String?,
      contactPhone: json['contactPhone'] as String,
      price: (json['price'] as num).toDouble(),
      isFree: json['isFree'] as bool? ?? false,
      openingTime: json['openingTime'] as String?,
      closingTime: json['closingTime'] as String?,
      facilities: (json['facilities'] as List?)
              ?.map((f) => Facility.fromJson(f as Map<String, dynamic>))
              .toList() ??
          [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      verified: json['verified'] as bool? ?? false,
      featured: json['featured'] as bool? ?? false,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
      rules: List<String>.from(json['rules'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'categoryId': categoryId,
      'description': description,
      'images': images,
      'address': address,
      'city': city,
      'state': state,
      'latitude': latitude,
      'longitude': longitude,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'price': price,
      'isFree': isFree,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'facilities': facilities.map((f) => f.toJson()).toList(),
      'rating': rating,
      'reviewCount': reviewCount,
      'verified': verified,
      'featured': featured,
      'lastUpdated': lastUpdated?.toIso8601String(),
      'rules': rules,
    };
  }

  /// Returns a formatted timing string combining opening and closing times.
  String get timings {
    if (openingTime != null && closingTime != null) {
      return '$openingTime – $closingTime';
    }
    if (openingTime != null) return 'Opens $openingTime';
    if (closingTime != null) return 'Until $closingTime';
    return 'Open 24 hours';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Accommodation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          categoryId == other.categoryId;

  @override
  int get hashCode => Object.hash(id, title, categoryId);

  @override
  String toString() => 'Accommodation(id: $id, title: $title, city: $city)';
}
