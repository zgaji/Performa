class Cafe {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final int priceLevel;
  final List<String> photos;
  final List<String> types;
  final String? phoneNumber;
  final String? website;
  final bool isOpen;
  final String? openingHours;
  final int totalReviews;
  final double distance; // in kilometers
  final List<String> amenities; // WiFi, pet-friendly, etc.

  Cafe({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.priceLevel,
    this.photos = const [],
    this.types = const [],
    this.phoneNumber,
    this.website,
    this.isOpen = true,
    this.openingHours,
    this.totalReviews = 0,
    this.distance = 0.0,
    this.amenities = const [],
  });

  factory Cafe.fromJson(Map<String, dynamic> json) {
    return Cafe(
      id: json['place_id'] ?? '',
      name: json['name'] ?? '',
      address: json['formatted_address'] ?? '',
      latitude: json['geometry']?['location']?['lat']?.toDouble() ?? 0.0,
      longitude: json['geometry']?['location']?['lng']?.toDouble() ?? 0.0,
      rating: json['rating']?.toDouble() ?? 0.0,
      priceLevel: json['price_level'] ?? 0,
      photos: (json['photos'] as List<dynamic>?)
          ?.map((photo) => photo['photo_reference'] as String)
          .toList() ?? [],
      types: (json['types'] as List<dynamic>?)
          ?.map((type) => type as String)
          .toList() ?? [],
      phoneNumber: json['formatted_phone_number'],
      website: json['website'],
      isOpen: json['opening_hours']?['open_now'] ?? true,
      openingHours: json['opening_hours']?['weekday_text']?.join('\n'),
      totalReviews: json['user_ratings_total'] ?? 0,
      amenities: _extractAmenities(json),
    );
  }

  static List<String> _extractAmenities(Map<String, dynamic> json) {
    List<String> amenities = [];
    
    // Check for WiFi
    if (json['types']?.contains('wifi') == true) {
      amenities.add('WiFi');
    }
    
    // Check for pet-friendly
    if (json['types']?.contains('pet_friendly') == true) {
      amenities.add('Pet Friendly');
    }
    
    // Check for outdoor seating
    if (json['types']?.contains('outdoor_seating') == true) {
      amenities.add('Outdoor Seating');
    }
    
    // Check for parking
    if (json['types']?.contains('parking') == true) {
      amenities.add('Parking');
    }
    
    return amenities;
  }

  String get priceLevelText {
    switch (priceLevel) {
      case 1:
        return '\$';
      case 2:
        return '\$\$';
      case 3:
        return '\$\$\$';
      case 4:
        return '\$\$\$\$';
      default:
        return 'N/A';
    }
  }

  String get distanceText {
    if (distance < 1) {
      return '${(distance * 1000).round()}m';
    } else {
      return '${distance.toStringAsFixed(1)}km';
    }
  }
}
