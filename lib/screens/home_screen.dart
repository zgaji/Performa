import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/location_provider.dart';
import '../providers/cafe_provider.dart';
import '../widgets/search_bar.dart' as custom;
import '../widgets/cafe_list_bottom_sheet.dart';
import '../widgets/filter_bottom_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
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
      _updateMarkers();
    }
  }

  void _updateMarkers() {
    final cafeProvider = Provider.of<CafeProvider>(context, listen: false);
    Set<Marker> markers = {};
    
    for (var cafe in cafeProvider.cafes) {
      markers.add(
        Marker(
          markerId: MarkerId(cafe.id),
          position: LatLng(cafe.latitude, cafe.longitude),
          infoWindow: InfoWindow(
            title: cafe.name,
            snippet: '${cafe.rating} ⭐ • ${cafe.priceLevelText}',
          ),
          onTap: () => _showCafeDetails(cafe),
        ),
      );
    }
    
    setState(() {
      _markers = markers;
    });
  }

  void _showCafeDetails(cafe) {
    // TODO: Navigate to cafe detail screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${cafe.name} details coming soon!')),
    );
  }

  void _onSearch(String query) {
    final cafeProvider = Provider.of<CafeProvider>(context, listen: false);
    cafeProvider.filterCafes(query, {});
    _updateMarkers();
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
              // Map View
              GoogleMap(
                onMapCreated: (GoogleMapController controller) {
                  _mapController = controller;
                },
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    locationProvider.currentPosition!.latitude,
                    locationProvider.currentPosition!.longitude,
                  ),
                  zoom: 15.0,
                ),
                markers: _markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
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
                      _mapController?.animateCamera(
                        CameraUpdate.newLatLng(
                          LatLng(cafe.latitude, cafe.longitude),
                        ),
                      );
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
