/// Represents the criteria used for querying and filtering accommodations in StaySathi.
///
/// Designed to be backend-ready, support deep linking, and future expansions.
class SearchCriteria {
  /// General text search query matching titles, cities, or addresses.
  final String query;

  /// Specifically selected city filter.
  final String? city;

  /// Accommodation category identifier filter.
  final String? categoryId;

  /// Whether to filter for verified listings only.
  final bool verifiedOnly;

  /// Whether to filter for free stays only.
  final bool freeOnly;

  /// The maximum price limit in INR per night.
  final double? maxPrice;

  const SearchCriteria({
    this.query = '',
    this.city,
    this.categoryId,
    this.verifiedOnly = false,
    this.freeOnly = false,
    this.maxPrice,
  });

  /// Factory constructor to parse criteria from standard JSON map.
  factory SearchCriteria.fromJson(Map<String, dynamic> json) {
    return SearchCriteria(
      query: json['query'] as String? ?? '',
      city: json['city'] as String?,
      categoryId: json['categoryId'] as String?,
      verifiedOnly: json['verifiedOnly'] as bool? ?? false,
      freeOnly: json['freeOnly'] as bool? ?? false,
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
    );
  }

  /// Parses search criteria from a URI query parameter string map.
  factory SearchCriteria.fromQueryParameters(Map<String, String> params) {
    return SearchCriteria(
      query: params['q'] ?? '',
      city: params['city'],
      categoryId: params['category'],
      verifiedOnly: params['verified'] == 'true',
      freeOnly: params['free'] == 'true',
      maxPrice: params['maxPrice'] != null ? double.tryParse(params['maxPrice']!) : null,
    );
  }

  /// Converts the criteria to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'city': city,
      'categoryId': categoryId,
      'verifiedOnly': verifiedOnly,
      'freeOnly': freeOnly,
      'maxPrice': maxPrice,
    };
  }

  /// Converts the criteria to query parameters map for GoRouter navigation.
  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    if (query.isNotEmpty) params['q'] = query;
    if (city != null && city!.isNotEmpty) params['city'] = city!;
    if (categoryId != null && categoryId!.isNotEmpty) params['category'] = categoryId!;
    if (verifiedOnly) params['verified'] = 'true';
    if (freeOnly) params['free'] = 'true';
    if (maxPrice != null) params['maxPrice'] = maxPrice!.toStringAsFixed(0);
    return params;
  }

  SearchCriteria copyWith({
    String? query,
    String? city,
    String? categoryId,
    bool? verifiedOnly,
    bool? freeOnly,
    double? maxPrice,
  }) {
    return SearchCriteria(
      query: query ?? this.query,
      city: city ?? this.city,
      categoryId: categoryId ?? this.categoryId,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      freeOnly: freeOnly ?? this.freeOnly,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchCriteria &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          city == other.city &&
          categoryId == other.categoryId &&
          verifiedOnly == other.verifiedOnly &&
          freeOnly == other.freeOnly &&
          maxPrice == other.maxPrice;

  @override
  int get hashCode => Object.hash(
        query,
        city,
        categoryId,
        verifiedOnly,
        freeOnly,
        maxPrice,
      );

  @override
  String toString() =>
      'SearchCriteria(query: $query, city: $city, categoryId: $categoryId, verifiedOnly: $verifiedOnly)';
}
