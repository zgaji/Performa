# API Setup Guide for Performa

## 🔑 Required API Keys

To make the app fully functional, you need to obtain and configure the following API keys:

### 1. ✅ Claude AI API Key (Already Provided)
- **Status**: ✅ Configured
- **Key**: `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`
- **Location**: `lib/config/api_config.dart`

### 2. 🔧 Google Places API Key (Required)
- **Status**: ❌ Needs Setup
- **Purpose**: Fetch real café data, ratings, and details
- **Cost**: Pay-per-use (first $200/month free)

#### How to get Google Places API Key:
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable these APIs:
   - **Places API**
   - **Maps JavaScript API** (for web)
   - **Geocoding API**
4. Go to "Credentials" → "Create Credentials" → "API Key"
5. Restrict the API key to your app (recommended)
6. Copy the API key

#### Configure the API Key:
1. Open `lib/config/api_config.dart`
2. Replace `YOUR_GOOGLE_PLACES_API_KEY` with your actual key
3. Also update `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_ACTUAL_GOOGLE_MAPS_API_KEY" />
   ```

### 3. 🗺️ Google Maps API Key (Required for Map Display)
- **Status**: ❌ Needs Setup
- **Purpose**: Display interactive maps
- **Cost**: Pay-per-use (first $200/month free)

#### How to get Google Maps API Key:
1. Use the same Google Cloud project as above
2. Enable **Maps SDK for Android** and **Maps JavaScript API**
3. Use the same API key as Google Places (or create a separate one)

## 🚀 Quick Setup

### Option 1: Use Mock Data (No API Keys Required)
1. Open `lib/config/api_config.dart`
2. Set `useMockData = true`
3. Run the app - it will use sample data

### Option 2: Use Real APIs (Recommended)
1. Get Google Places API key (see above)
2. Update `lib/config/api_config.dart`:
   ```dart
   static const String googlePlacesApiKey = 'YOUR_ACTUAL_API_KEY';
   ```
3. Update `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_ACTUAL_API_KEY" />
   ```
4. Set `useMockData = false` in `api_config.dart`
5. Run the app with real data!

## 🧪 Testing the APIs

### Test Claude AI Integration:
1. Search for: "quiet café with WiFi near Makati"
2. The app should process this with Claude AI
3. Check the console for Claude API responses

### Test Google Places Integration:
1. Enable location services
2. Search for cafes
3. You should see real café data with ratings and details

## 💰 Cost Estimation

- **Claude AI**: ~$0.01-0.05 per search query
- **Google Places**: ~$0.017 per request
- **Google Maps**: ~$0.007 per map load

**Estimated monthly cost for moderate usage**: $5-20

## 🔒 Security Notes

- Never commit API keys to version control
- Use environment variables in production
- Restrict API keys to specific apps/domains
- Monitor usage in Google Cloud Console

## 🐛 Troubleshooting

### "API key not valid" error:
- Check if the API key is correctly copied
- Verify the API is enabled in Google Cloud Console
- Check if the API key has proper restrictions

### "No cafes found" error:
- Verify Google Places API is enabled
- Check if location permissions are granted
- Try a different search query

### Claude AI not working:
- Check internet connection
- Verify the API key is valid
- Check console for error messages

## 📞 Support

If you encounter issues:
1. Check the console logs for error messages
2. Verify all API keys are correctly configured
3. Ensure all required APIs are enabled
4. Check your internet connection

---

**Next Steps**: Once you have the Google API keys, the app will be fully functional with real café data and AI-powered recommendations!
