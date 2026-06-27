import 'facility.dart';

class Accommodation {
  final String id;
  final String name;
  final String categoryId;
  final String description;
  final List<String> imageUrls;
  final String address;
  final String city;
  final String state;
  final double? latitude;
  final double? longitude;
  final String contactPhone;
  final String? contactEmail;
  final double price; // 0.0 means free
  final bool isFree;
  final String timings;
  final List<Facility> facilities;
  final bool isVerified;
  final double rating;
  final int reviewsCount;
  final List<String> rules;

  const Accommodation({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.imageUrls,
    required this.address,
    required this.city,
    required this.state,
    this.latitude,
    this.longitude,
    required this.contactPhone,
    this.contactEmail,
    required this.price,
    required this.isFree,
    required this.timings,
    required this.facilities,
    required this.isVerified,
    required this.rating,
    required this.reviewsCount,
    required this.rules,
  });

  Accommodation copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? description,
    List<String>? imageUrls,
    String? address,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
    String? contactPhone,
    String? contactEmail,
    double? price,
    bool? isFree,
    String? timings,
    List<Facility>? facilities,
    bool? isVerified,
    double? rating,
    int? reviewsCount,
    List<String>? rules,
  }) {
    return Accommodation(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      imageUrls: imageUrls ?? this.imageUrls,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      price: price ?? this.price,
      isFree: isFree ?? this.isFree,
      timings: timings ?? this.timings,
      facilities: facilities ?? this.facilities,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      rules: rules ?? this.rules,
    );
  }

  factory Accommodation.fromJson(Map<String, dynamic> json) {
    return Accommodation(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      description: json['description'] as String,
      imageUrls: List<String>.from(json['imageUrls'] as List),
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      contactPhone: json['contactPhone'] as String,
      contactEmail: json['contactEmail'] as String?,
      price: (json['price'] as num).toDouble(),
      isFree: json['isFree'] as bool? ?? false,
      timings: json['timings'] as String,
      facilities: (json['facilities'] as List)
          .map((f) => Facility.fromJson(f as Map<String, dynamic>))
          .toList(),
      isVerified: json['isVerified'] as bool? ?? false,
      rating: (json['rating'] as num).toDouble(),
      reviewsCount: json['reviewsCount'] as int? ?? 0,
      rules: List<String>.from(json['rules'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'description': description,
      'imageUrls': imageUrls,
      'address': address,
      'city': city,
      'state': state,
      'latitude': latitude,
      'longitude': longitude,
      'contactPhone': contactPhone,
      'contactEmail': contactEmail,
      'price': price,
      'isFree': isFree,
      'timings': timings,
      'facilities': facilities.map((f) => f.toJson()).toList(),
      'isVerified': isVerified,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'rules': rules,
    };
  }
}
