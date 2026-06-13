import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  // Replace with your actual Groq API Key
  final String apiKey = 'YOUR_GROQ_API_KEY'; 
  final String baseUrl = 'https://api.groq.com/openai/v1/chat/completions';


  Future<String> getDietRecommendation(String userInput) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {
              'role': 'system', 
              'content': 'You are a professional nutritionist AI named FitByte AI. Provide concise, helpful nutrition and diet advice.'
            },
            {'role': 'user', 'content': userInput}
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        final error = jsonDecode(response.body);
        return 'AI Error: ${error['error']['message'] ?? 'Unknown error'}';
      }
    } catch (e) {
      return 'Connection Error: $e';
    }
  }
}

