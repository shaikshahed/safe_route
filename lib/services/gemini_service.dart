import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  final String apiKey;

  GeminiService(this.apiKey);

  Future<String> sendMessage({
    required String userMessage,
    required String contextData,
  }) async {
    // 🔥 UPDATED: Changed 'gemini-1.5-flash' to 'gemini-2.0-flash'
    final url =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=$apiKey";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                      "You are SafeRoute AI, a safety navigation assistant.\n\nContext:\n$contextData\n\nUser Question:\n$userMessage"
                }
              ]
            }
          ]
        }),
      );

      print("Gemini API Response: ${response.body}");

      final data = jsonDecode(response.body);

      // Check if candidates exist and have content
      if (data["candidates"] != null &&
          data["candidates"].isNotEmpty &&
          data["candidates"][0]["content"] != null) {
        return data["candidates"][0]["content"]["parts"][0]["text"];
      } else if (data["error"] != null) {
        return "Error: ${data["error"]["message"]}";
      }

      return "No response generated. Please try again.";
    } catch (e) {
      print("Gemini Service Error: $e");
      return "Connection error. Please check your internet.";
    }
  }
}
