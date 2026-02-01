import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // ⚠️ Never hardcode API keys in production
  static const String _apiKey = 'AIzaSyBJKliXZpsYMjqi1OU6OFY-yA57Zh30aWg';

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  /// 🌱 Analyze crop image (Vision + Text)
  Future<String> analyzeCropImage({
    required List<int> imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    const prompt = '''
You are an agricultural expert.

IMPORTANT INSTRUCTIONS:
Do not use markdown.
Do not use bullet points.
Do not use *, -, or #.
Return plain text only.

Respond strictly in this format:

Crop Name:
Disease Name:
Symptoms:
Causes:
Treatment:
Prevention:
''';

    final payload = {
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": prompt},
            {
              "inline_data": {
                "mime_type": mimeType,
                "data": base64Encode(imageBytes),
              }
            }
          ]
        }
      ]
    };

    return _send(payload);
  }

  /// 💬 Text-only chat
  Future<String> chat({
    required String message,
  }) async {
    final payload = {
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": message}
          ]
        }
      ]
    };

    return _send(payload);
  }

  /// 🔧 HTTP handler
  Future<String> _send(Map<String, dynamic> payload) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: const {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final rawText = decoded['candidates']
                ?[0]
                ?['content']
                ?['parts']
                ?[0]
                ?['text'] ??
            'No response from Gemini';

        return _cleanText(rawText);
      }

      return decoded['error']?['message'] ??
          'API Error: ${response.statusCode}';
    } catch (e) {
      return 'Network error: $e';
    }
  }

  /// 🧹 Remove unwanted formatting characters
  String _cleanText(String text) {
    return text
        .replaceAll('*', '')
        .replaceAll('#', '')
        .replaceAll('-', '')
        .trim();
  }
}
