import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/cafe.dart';
import '../config/api_config.dart';

class GooglePlacesService {
  static const String _baseUrl = ApiConfig.googlePlacesBaseUrl;
  static const String _apiKey = ApiConfig.googlePlacesApiKey;
  
  static Future<List<Cafe>> searchNearbyCafes({
    required double latitude,
    required double longitude,
    required String query,
    int radius = 5000, // 5km radius
  }) async {
    try {
      // First, search for places
      final searchUrl = '$_baseUrl/textsearch/json';
      final searchParams = {
        'query': '$query near me',
        'location': '$latitude,$longitude',
        'radius': radius.toString(),
        'type': 'cafe',
        'key': _apiKey,
      };
      
      final searchUri = Uri.parse(searchUrl).replace(queryParameters: searchParams);
      final searchResponse = await http.get(searchUri);
      
      if (searchResponse.statusCode == 200) {
        final searchData = jsonDecode(searchResponse.body);
        final places = searchData['results'] as List<dynamic>;
        
        if (places.isEmpty) {
          return [];
        }
        
        // Get detailed information for each place
        List<Cafe> cafes = [];
        for (final place in places.take(10)) { // Limit to 10 results
          try {
            final placeId = place['place_id'] as String;
            final details = await _getPlaceDetails(placeId);
            if (details != null) {
              final cafe = Cafe.fromJson(details);
              // Calculate distance
              final cafeWithDistance = _calculateDistance(cafe, latitude, longitude);
              cafes.add(cafeWithDistance);
            }
          } catch (e) {
            print('Error getting details for place: $e');
            continue;
          }
        }
        
        return cafes;
      } else {
        throw Exception('Google Places API error: ${searchResponse.statusCode}');
      }
    } catch (e) {
      print('Google Places search error: $e');
      return [];
    }
  }
  
  static Future<Map<String, dynamic>?> _getPlaceDetails(String placeId) async {
    try {
      final detailsUrl = '$_baseUrl/details/json';
      final detailsParams = {
        'place_id': placeId,
        'fields': 'name,formatted_address,geometry,rating,price_level,photos,types,formatted_phone_number,website,opening_hours,user_ratings_total',
        'key': _apiKey,
      };
      
      final detailsUri = Uri.parse(detailsUrl).replace(queryParameters: detailsParams);
      final detailsResponse = await http.get(detailsUri);
      
      if (detailsResponse.statusCode == 200) {
        final detailsData = jsonDecode(detailsResponse.body);
        return detailsData['result'];
      }
    } catch (e) {
      print('Error getting place details: $e');
    }
    return null;
  }
  
  static Cafe _calculateDistance(Cafe cafe, double userLat, double userLng) {
    // Haversine formula to calculate distance
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    final lat1Rad = userLat * (3.14159265359 / 180);
    final lat2Rad = cafe.latitude * (3.14159265359 / 180);
    final deltaLatRad = (cafe.latitude - userLat) * (3.14159265359 / 180);
    final deltaLngRad = (cafe.longitude - userLng) * (3.14159265359 / 180);
    
    final a = sin(deltaLatRad / 2) * sin(deltaLatRad / 2) +
        cos(lat1Rad) * cos(lat2Rad) *
        sin(deltaLngRad / 2) * sin(deltaLngRad / 2);
    final c = 2 * asin(sqrt(a));
    final distance = earthRadius * c;
    
    return Cafe(
      id: cafe.id,
      name: cafe.name,
      address: cafe.address,
      latitude: cafe.latitude,
      longitude: cafe.longitude,
      rating: cafe.rating,
      priceLevel: cafe.priceLevel,
      photos: cafe.photos,
      types: cafe.types,
      phoneNumber: cafe.phoneNumber,
      website: cafe.website,
      isOpen: cafe.isOpen,
      openingHours: cafe.openingHours,
      totalReviews: cafe.totalReviews,
      distance: distance,
      amenities: cafe.amenities,
    );
  }
  
  static Future<List<Cafe>> searchCafesByText({
    required double latitude,
    required double longitude,
    required String searchText,
    int radius = 5000,
  }) async {
    try {
      final searchUrl = '$_baseUrl/textsearch/json';
      final searchParams = {
        'query': searchText,
        'location': '$latitude,$longitude',
        'radius': radius.toString(),
        'type': 'cafe',
        'key': _apiKey,
      };
      
      final searchUri = Uri.parse(searchUrl).replace(queryParameters: searchParams);
      final searchResponse = await http.get(searchUri);
      
      if (searchResponse.statusCode == 200) {
        final searchData = jsonDecode(searchResponse.body);
        final places = searchData['results'] as List<dynamic>;
        
        List<Cafe> cafes = [];
        for (final place in places.take(10)) {
          try {
            final placeId = place['place_id'] as String;
            final details = await _getPlaceDetails(placeId);
            if (details != null) {
              final cafe = Cafe.fromJson(details);
              final cafeWithDistance = _calculateDistance(cafe, latitude, longitude);
              cafes.add(cafeWithDistance);
            }
          } catch (e) {
            print('Error getting details for place: $e');
            continue;
          }
        }
        
        return cafes;
      } else {
        throw Exception('Google Places API error: ${searchResponse.statusCode}');
      }
    } catch (e) {
      print('Google Places text search error: $e');
      return [];
    }
  }
}
