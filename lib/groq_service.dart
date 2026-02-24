import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  GroqService({required this.apiKey});

  final String apiKey;
  static const _url = 'https://api.groq.com/openai/v1/chat/completions';

  Future<String> reply({
    required List<Map<String, String>> messages,
    String model = 'llama-3.1-8b-instant',
  }) async {
    final res = await http.post(
      Uri.parse(_url),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'messages': messages,
        'temperature': 0.7,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Groq HTTP ${res.statusCode}: ${res.body}');
    }

    // ✅ ФИКС КОДИРОВКИ: лечит "ÐÑÐ¸..."
    final fixedJson = utf8.decode(latin1.encode(res.body));

    final data = jsonDecode(fixedJson) as Map<String, dynamic>;
    final choices = data['choices'] as List;
    final msg = (choices.first as Map)['message'] as Map;

    return (msg['content'] as String?) ?? '';
  }
}
