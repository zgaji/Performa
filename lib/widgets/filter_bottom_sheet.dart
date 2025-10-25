import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cafe_provider.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  double _minRating = 0.0;
  int _maxPriceLevel = 4;
  final List<String> _selectedAmenities = [];

  final List<String> _availableAmenities = [
    'WiFi',
    'Pet Friendly',
    'Outdoor Seating',
    'Parking',
    'Quiet Environment',
    'Study Space',
    'Wheelchair Accessible',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Filter Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating Filter
                  Text(
                    'Minimum Rating',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('${_minRating.toStringAsFixed(1)} ⭐'),
                      Expanded(
                        child: Slider(
                          value: _minRating,
                          min: 0.0,
                          max: 5.0,
                          divisions: 50,
                          onChanged: (value) {
                            setState(() {
                              _minRating = value;
                            });
                          },
                        ),
                      ),
                      Text('5.0 ⭐'),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Price Level Filter
                  Text(
                    'Maximum Price Level',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('\$'),
                      Expanded(
                        child: Slider(
                          value: _maxPriceLevel.toDouble(),
                          min: 1.0,
                          max: 4.0,
                          divisions: 3,
                          onChanged: (value) {
                            setState(() {
                              _maxPriceLevel = value.round();
                            });
                          },
                        ),
                      ),
                      Text('\$\$\$\$'),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Amenities Filter
                  Text(
                    'Amenities',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _availableAmenities.map((amenity) {
                      final isSelected = _selectedAmenities.contains(amenity);
                      return FilterChip(
                        label: Text(amenity),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedAmenities.add(amenity);
                            } else {
                              _selectedAmenities.remove(amenity);
                            }
                          });
                        },
                        selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        checkmarkColor: Theme.of(context).colorScheme.primary,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          
          // Apply Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                child: const Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _minRating = 0.0;
      _maxPriceLevel = 4;
      _selectedAmenities.clear();
    });
  }

  void _applyFilters() {
    final cafeProvider = Provider.of<CafeProvider>(context, listen: false);
    
    Map<String, dynamic> filters = {
      'minRating': _minRating,
      'maxPriceLevel': _maxPriceLevel,
      'amenities': _selectedAmenities,
    };
    
    cafeProvider.filterCafes(cafeProvider.searchQuery, filters);
    Navigator.pop(context);
  }
}
