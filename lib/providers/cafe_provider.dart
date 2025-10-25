import 'package:flutter/foundation.dart';
import '../models/cafe.dart';
import '../services/claude_api_service.dart';
import '../services/google_places_service.dart';
import '../config/api_config.dart';

class CafeProvider with ChangeNotifier {
  List<Cafe> _cafes = [];
  List<Cafe> _filteredCafes = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  Map<String, dynamic> _filters = {};

  List<Cafe> get cafes => _filteredCafes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  Future<void> searchCafes({
    required double latitude,
    required double longitude,
    String query = '',
    Map<String, dynamic>? filters,
  }) async {
    _isLoading = true;
    _error = null;
    _searchQuery = query;
    _filters = filters ?? {};
    notifyListeners();

    try {
      if (ApiConfig.useMockData) {
        // Use mock data for development
        await Future.delayed(const Duration(seconds: 1));
        _cafes = _getMockCafes(latitude, longitude);
        _filteredCafes = _applyFilters(_cafes, query, _filters);
      } else {
        // Use real APIs
        List<Cafe> cafes = [];
        
        if (query.isNotEmpty) {
          // Process query with Claude AI
          final claudeResult = await ClaudeApiService.processSearchQuery(query);
          final processedQuery = _buildSearchQuery(claudeResult);
          
          // Search with Google Places
          cafes = await GooglePlacesService.searchCafesByText(
            latitude: latitude,
            longitude: longitude,
            searchText: processedQuery,
          );
          
          // Rank results with Claude AI
          if (cafes.isNotEmpty) {
            final cafeData = cafes.map((cafe) => {
              'name': cafe.name,
              'rating': cafe.rating,
              'amenities': cafe.amenities,
            }).toList();
            
            final rankedNames = await ClaudeApiService.rankCafes(
              cafes: cafeData,
              context: claudeResult['context'] ?? 'general',
              preferences: List<String>.from(claudeResult['filters'] ?? []),
            );
            
            // Reorder cafes based on Claude's ranking
            cafes = _reorderCafesByRanking(cafes, rankedNames);
          }
        } else {
          // Search for nearby cafes
          cafes = await GooglePlacesService.searchNearbyCafes(
            latitude: latitude,
            longitude: longitude,
            query: 'cafe coffee shop',
          );
        }
        
        _cafes = cafes;
        _filteredCafes = _applyFilters(_cafes, query, _filters);
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error searching cafes: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterCafes(String query, Map<String, dynamic> filters) {
    _searchQuery = query;
    _filters = filters;
    _filteredCafes = _applyFilters(_cafes, query, filters);
    notifyListeners();
  }

  List<Cafe> _applyFilters(List<Cafe> cafes, String query, Map<String, dynamic> filters) {
    List<Cafe> filtered = List.from(cafes);

    // Text search
    if (query.isNotEmpty) {
      filtered = filtered.where((cafe) {
        return cafe.name.toLowerCase().contains(query.toLowerCase()) ||
               cafe.address.toLowerCase().contains(query.toLowerCase()) ||
               cafe.amenities.any((amenity) => 
                 amenity.toLowerCase().contains(query.toLowerCase()));
      }).toList();
    }

    // Rating filter
    if (filters.containsKey('minRating')) {
      double minRating = filters['minRating'];
      filtered = filtered.where((cafe) => cafe.rating >= minRating).toList();
    }

    // Price level filter
    if (filters.containsKey('maxPriceLevel')) {
      int maxPrice = filters['maxPriceLevel'];
      filtered = filtered.where((cafe) => cafe.priceLevel <= maxPrice).toList();
    }

    // Amenities filter
    if (filters.containsKey('amenities')) {
      List<String> requiredAmenities = filters['amenities'];
      filtered = filtered.where((cafe) {
        return requiredAmenities.every((amenity) => 
          cafe.amenities.any((cafeAmenity) => 
            cafeAmenity.toLowerCase().contains(amenity.toLowerCase())));
      }).toList();
    }

    // Sort by distance
    filtered.sort((a, b) => a.distance.compareTo(b.distance));

    return filtered;
  }

  List<Cafe> _getMockCafes(double latitude, double longitude) {
    // Mock data for development
    return [
      Cafe(
        id: '1',
        name: 'Blue Bottle Coffee',
        address: '123 Coffee Street, Makati City',
        latitude: latitude + 0.001,
        longitude: longitude + 0.001,
        rating: 4.5,
        priceLevel: 3,
        photos: [],
        types: ['cafe', 'coffee_shop'],
        phoneNumber: '+63 2 1234 5678',
        website: 'https://bluebottlecoffee.com',
        isOpen: true,
        totalReviews: 150,
        distance: 0.5,
        amenities: ['WiFi', 'Outdoor Seating'],
      ),
      Cafe(
        id: '2',
        name: 'The Coffee Bean & Tea Leaf',
        address: '456 Business Ave, Makati City',
        latitude: latitude + 0.002,
        longitude: longitude - 0.001,
        rating: 4.2,
        priceLevel: 2,
        photos: [],
        types: ['cafe', 'coffee_shop'],
        phoneNumber: '+63 2 2345 6789',
        isOpen: true,
        totalReviews: 89,
        distance: 0.8,
        amenities: ['WiFi', 'Parking'],
      ),
      Cafe(
        id: '3',
        name: 'Starbucks Reserve',
        address: '789 Premium Plaza, Makati City',
        latitude: latitude - 0.001,
        longitude: longitude + 0.002,
        rating: 4.7,
        priceLevel: 4,
        photos: [],
        types: ['cafe', 'coffee_shop', 'premium'],
        phoneNumber: '+63 2 3456 7890',
        isOpen: true,
        totalReviews: 203,
        distance: 1.2,
        amenities: ['WiFi', 'Outdoor Seating', 'Pet Friendly'],
      ),
      Cafe(
        id: '4',
        name: 'Local Brew Co.',
        address: '321 Artisan Lane, Makati City',
        latitude: latitude + 0.003,
        longitude: longitude + 0.003,
        rating: 4.0,
        priceLevel: 2,
        photos: [],
        types: ['cafe', 'local', 'artisan'],
        phoneNumber: '+63 2 4567 8901',
        isOpen: false,
        totalReviews: 67,
        distance: 1.5,
        amenities: ['WiFi', 'Pet Friendly'],
      ),
      Cafe(
        id: '5',
        name: 'Quiet Corner Café',
        address: '654 Study Street, Makati City',
        latitude: latitude - 0.002,
        longitude: longitude - 0.002,
        rating: 4.3,
        priceLevel: 1,
        photos: [],
        types: ['cafe', 'quiet', 'study'],
        phoneNumber: '+63 2 5678 9012',
        isOpen: true,
        totalReviews: 45,
        distance: 0.9,
        amenities: ['WiFi', 'Quiet Environment'],
      ),
    ];
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _buildSearchQuery(Map<String, dynamic> claudeResult) {
    final location = claudeResult['location'] ?? 'nearby';
    final filters = List<String>.from(claudeResult['filters'] ?? []);
    
    String query = 'cafe coffee shop';
    
    if (location != 'nearby') {
      query += ' in $location';
    }
    
    if (filters.isNotEmpty) {
      query += ' ${filters.join(' ')}';
    }
    
    return query;
  }

  List<Cafe> _reorderCafesByRanking(List<Cafe> cafes, List<String> rankedNames) {
    List<Cafe> reorderedCafes = [];
    
    // Add cafes in the order specified by Claude
    for (String name in rankedNames) {
      final cafe = cafes.firstWhere(
        (c) => c.name.toLowerCase() == name.toLowerCase(),
        orElse: () => cafes.first, // Fallback if name doesn't match exactly
      );
      reorderedCafes.add(cafe);
    }
    
    // Add any remaining cafes that weren't in the ranking
    for (Cafe cafe in cafes) {
      if (!reorderedCafes.any((c) => c.id == cafe.id)) {
        reorderedCafes.add(cafe);
      }
    }
    
    return reorderedCafes;
  }
}
