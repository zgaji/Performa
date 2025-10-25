# Performa - AI-Powered Café Discovery App

Performa is a Flutter-based mobile application that helps users discover cafés near their location using AI-powered personalization through Claude AI. The app combines real-time location services, Google Places data, and an intelligent recommendation engine to deliver a seamless café discovery experience.

## Features

- 🗺️ **Interactive Map View** - Browse cafés on an interactive Google Map
- 🔍 **Natural Language Search** - Search using conversational queries like "quiet café with WiFi near Makati"
- 📱 **Clean, Modern UI** - Beautiful Material Design interface
- ⭐ **Smart Filtering** - Filter by rating, price level, and amenities
- 📍 **Location Services** - Automatic location detection and nearby café discovery
- 📋 **List & Map Views** - Toggle between detailed list and map views
- 🏷️ **Rich Café Information** - Ratings, reviews, amenities, and contact details

## Screenshots

*Screenshots will be added once the app is running*

## Tech Stack

- **Frontend**: Flutter (Dart)
- **Maps**: Google Maps Flutter
- **Location**: Geolocator
- **State Management**: Provider
- **HTTP Requests**: HTTP package
- **UI Components**: Material Design 3
- **Backend**: Firebase (planned)

## Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code
- Google Maps API Key
- Android device or emulator

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd performa
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Google Maps API

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - Maps SDK for Android
   - Places API
   - Geocoding API
4. Create credentials (API Key)
5. Replace `YOUR_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml` with your actual API key

### 4. Configure iOS (if building for iOS)

Add your Google Maps API key to `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── cafe.dart            # Café data model
├── providers/
│   ├── cafe_provider.dart   # Café state management
│   └── location_provider.dart # Location state management
├── screens/
│   └── home_screen.dart     # Main screen with map and search
├── widgets/
│   ├── cafe_card.dart       # Café list item widget
│   ├── cafe_list_bottom_sheet.dart # Bottom sheet for café list
│   ├── filter_bottom_sheet.dart    # Filter options bottom sheet
│   └── search_bar.dart      # Search input widget
└── theme/
    └── app_theme.dart       # App theme and styling
```

## Key Features Implementation

### 1. Natural Language Search
The search bar accepts conversational queries that will be processed by Claude AI to extract:
- Location preferences (e.g., "near Makati")
- Amenity requirements (e.g., "WiFi", "quiet")
- Context (e.g., "study spot", "romantic")

### 2. Smart Filtering
Users can filter cafés by:
- Minimum rating (0-5 stars)
- Maximum price level ($-$$$$)
- Amenities (WiFi, Pet Friendly, Outdoor Seating, etc.)

### 3. Location Services
- Automatic location detection
- Permission handling
- Real-time location updates

### 4. Map Integration
- Interactive Google Maps
- Custom markers for cafés
- Smooth camera animations
- Location tracking

## Future Enhancements

- [ ] Claude AI integration for natural language processing
- [ ] Firebase backend for user preferences and favorites
- [ ] Real-time café data from Google Places API
- [ ] User reviews and ratings
- [ ] Café detail screens
- [ ] Offline support
- [ ] Push notifications for nearby deals

## API Integration

### Google Places API
The app will integrate with Google Places API to fetch:
- Café names, addresses, and coordinates
- Ratings and reviews
- Photos and contact information
- Opening hours and price levels

### Claude AI Integration
Claude AI will process natural language queries to:
- Extract location preferences
- Identify amenity requirements
- Generate personalized recommendations
- Rank cafés based on user context

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the repository.

---

**Note**: This is a prototype application. The AI integration and real-time data features are planned for future implementation.