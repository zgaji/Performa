import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../providers/cafe_provider.dart';
import '../widgets/search_bar.dart' as custom;
import '../widgets/cafe_list_bottom_sheet.dart';
import '../widgets/filter_bottom_sheet.dart';

class HomeScreenWeb extends StatefulWidget {
  const HomeScreenWeb({super.key});

  @override
  State<HomeScreenWeb> createState() => _HomeScreenWebState();
}

class _HomeScreenWebState extends State<HomeScreenWeb> {
  bool _showList = false;

  @override
  void initState() {
    super.initState();
    // Delay initialization to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocation();
    });
  }

  Future<void> _initializeLocation() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    await locationProvider.getCurrentLocation();
    
    if (locationProvider.currentPosition != null) {
      _searchNearbyCafes();
    }
  }

  Future<void> _searchNearbyCafes() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final cafeProvider = Provider.of<CafeProvider>(context, listen: false);
    
    if (locationProvider.currentPosition != null) {
      await cafeProvider.searchCafes(
        latitude: locationProvider.currentPosition!.latitude,
        longitude: locationProvider.currentPosition!.longitude,
      );
    }
  }

  void _onSearch(String query) {
    final cafeProvider = Provider.of<CafeProvider>(context, listen: false);
    cafeProvider.filterCafes(query, {});
  }

  void _onFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  void _toggleListView() {
    setState(() {
      _showList = !_showList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<LocationProvider, CafeProvider>(
        builder: (context, locationProvider, cafeProvider, child) {
          if (locationProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Getting your location...'),
                ],
              ),
            );
          }

          if (locationProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    locationProvider.error!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      locationProvider.clearError();
                      _initializeLocation();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (locationProvider.currentPosition == null) {
            return const Center(
              child: Text('Location not available'),
            );
          }

          return Stack(
            children: [
              // Map Placeholder for Web
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.brown[100]!,
                      Colors.brown[50]!,
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 120,
                        color: Colors.brown[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Interactive Map',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.brown[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Map view will be available with Google Maps API key',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.brown[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Current Location',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Lat: ${locationProvider.currentPosition!.latitude.toStringAsFixed(4)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Lng: ${locationProvider.currentPosition!.longitude.toStringAsFixed(4)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Search Bar
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 16,
                right: 16,
                child: custom.SearchBar(
                  onSearch: _onSearch,
                  onFilter: _onFilter,
                ),
              ),
              
              // List Toggle Button
              Positioned(
                bottom: 100,
                right: 16,
                child: FloatingActionButton(
                  onPressed: _toggleListView,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Icon(
                    _showList ? Icons.map : Icons.list,
                    color: Colors.white,
                  ),
                ),
              ),
              
              // Location Button
              Positioned(
                bottom: 100,
                right: 80,
                child: FloatingActionButton(
                  onPressed: _searchNearbyCafes,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.my_location,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              
              // Bottom Sheet for Cafe List
              if (_showList)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: CafeListBottomSheet(
                    onCafeTap: (cafe) {
                      setState(() {
                        _showList = false;
                      });
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
