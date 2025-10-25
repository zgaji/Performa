class ApiConfig {
  // Claude AI API Configuration
  static const String claudeApiKey = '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';
  static const String claudeBaseUrl = 'https://api.anthropic.com/v1/messages';
  static const String claudeModel = 'claude-3-sonnet-20240229';
  
  // Google Places API Configuration
  // TODO: Replace with your actual Google Places API key
  static const String googlePlacesApiKey = 'YOUR_GOOGLE_PLACES_API_KEY';
  static const String googlePlacesBaseUrl = 'https://maps.googleapis.com/maps/api/place';
  
  // API Settings
  static const int defaultSearchRadius = 5000; // 5km in meters
  static const int maxSearchResults = 10;
  static const int requestTimeoutSeconds = 30;
  
  // Development Settings
  static const bool useMockData = true; // Set to true to use mock data instead of real APIs
  static const bool enableDebugLogs = true;
}
