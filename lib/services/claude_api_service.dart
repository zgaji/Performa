import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ClaudeApiService {
  static const String _baseUrl = ApiConfig.claudeBaseUrl;
  static const String _apiKey = ApiConfig.claudeApiKey;
  static const String _model = ApiConfig.claudeModel;

  static Future<Map<String, dynamic>> processSearchQuery(String query) async {
    try {
      final prompt = '''
You are a café recommendation AI. Extract location and preferences from this search query and return a JSON response.

Query: "$query"

Extract:
1. Location (if mentioned, otherwise return "nearby")
2. Preferences/attributes (like "quiet", "WiFi", "cozy", "study", "romantic", etc.)
3. Context (like "study spot", "date night", "work meeting", etc.)

Return ONLY a valid JSON object with this structure:
{
  "location": "extracted_location_or_nearby",
  "filters": ["extracted", "preferences"],
  "context": "extracted_context_or_general",
  "type": "cafe"
}

Examples:
- "quiet café with WiFi near Makati" → {"location": "Makati", "filters": ["quiet", "WiFi"], "context": "general", "type": "cafe"}
- "study spot with good coffee" → {"location": "nearby", "filters": ["study", "good coffee"], "context": "study", "type": "cafe"}
- "romantic date café" → {"location": "nearby", "filters": ["romantic"], "context": "date", "type": "cafe"}
''';

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': 1000,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'][0]['text'];
        
        // Extract JSON from the response
        final jsonMatch = RegExp(r'\{.*\}', multiLine: true, dotAll: true)
            .firstMatch(content);
        
        if (jsonMatch != null) {
          return jsonDecode(jsonMatch.group(0)!);
        } else {
          throw Exception('No valid JSON found in Claude response');
        }
      } else {
        throw Exception('Claude API error: ${response.statusCode}');
      }
    } catch (e) {
      print('Claude API Error: $e');
      // Fallback to simple parsing
      return _fallbackQueryParsing(query);
    }
  }

  static Map<String, dynamic> _fallbackQueryParsing(String query) {
    final lowerQuery = query.toLowerCase();
    
    // Extract location
    String location = 'nearby';
    final locationPatterns = [
      RegExp(r'near\s+(\w+)', caseSensitive: false),
      RegExp(r'in\s+(\w+)', caseSensitive: false),
      RegExp(r'at\s+(\w+)', caseSensitive: false),
    ];
    
    for (final pattern in locationPatterns) {
      final match = pattern.firstMatch(lowerQuery);
      if (match != null) {
        location = match.group(1) ?? 'nearby';
        break;
      }
    }
    
    // Extract filters
    List<String> filters = [];
    final filterKeywords = [
      'quiet', 'wifi', 'cozy', 'study', 'romantic', 'outdoor', 'pet', 'parking',
      'good coffee', 'matcha', 'latte', 'espresso', 'cheap', 'expensive'
    ];
    
    for (final keyword in filterKeywords) {
      if (lowerQuery.contains(keyword)) {
        filters.add(keyword);
      }
    }
    
    // Extract context
    String context = 'general';
    if (lowerQuery.contains('study') || lowerQuery.contains('work')) {
      context = 'study';
    } else if (lowerQuery.contains('date') || lowerQuery.contains('romantic')) {
      context = 'date';
    } else if (lowerQuery.contains('meeting') || lowerQuery.contains('business')) {
      context = 'business';
    }
    
    return {
      'location': location,
      'filters': filters,
      'context': context,
      'type': 'cafe',
    };
  }

  static Future<List<String>> rankCafes({
    required List<Map<String, dynamic>> cafes,
    required String context,
    required List<String> preferences,
  }) async {
    try {
      final prompt = '''
You are a café recommendation AI. Rank these cafés based on the user's context and preferences.

Context: $context
Preferences: ${preferences.join(', ')}

Cafés:
${cafes.map((cafe) => '${cafe['name']} - Rating: ${cafe['rating']}, Amenities: ${cafe['amenities']?.join(', ') ?? 'None'}').join('\n')}

Return ONLY a JSON array of café names in order of recommendation (best first):
["cafe_name_1", "cafe_name_2", ...]
''';

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': 500,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'][0]['text'];
        
        final jsonMatch = RegExp(r'\[.*\]', multiLine: true, dotAll: true)
            .firstMatch(content);
        
        if (jsonMatch != null) {
          return List<String>.from(jsonDecode(jsonMatch.group(0)!));
        }
      }
    } catch (e) {
      print('Claude ranking error: $e');
    }
    
    // Fallback: return original order
    return cafes.map((cafe) => cafe['name'] as String).toList();
  }
}
