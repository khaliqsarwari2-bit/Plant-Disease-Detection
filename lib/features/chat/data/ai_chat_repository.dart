import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/chat_message.dart';

class AiChatRepository {
  AiChatRepository({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    required this.temperature,
    required this.maxTokens,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String apiKey;
  final String model;
  final double temperature;
  final int maxTokens;
  final http.Client _client;

  Future<String> sendMessage(List<ChatMessage> history, String prompt) async {
    if (apiKey.isEmpty || apiKey == 'YOUR_AI_API_KEY') {
      throw Exception(
          'AI API is not configured. Add AI_API_KEY to your .env file.');
    }

    final uri =
        Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/chat/completions');
    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content':
            'You are Farmer Assistens, a careful agricultural assistant. Give practical, clear farming guidance. Ask for crop, location, growth stage, and symptoms when needed. Never present an uncertain diagnosis as fact. Avoid unsafe pesticide dosage advice; recommend checking local product labels and consulting a qualified agronomist.'
      },
      ...history.take(20).map((m) => {'role': m.role, 'content': m.content}),
      {'role': 'user', 'content': prompt},
    ];

    final response = await _client
        .post(
          uri,
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json'
          },
          body: jsonEncode({
            'model': model,
            'messages': messages,
            'temperature': temperature,
            'max_tokens': maxTokens,
          }),
        )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = 'AI request failed (${response.statusCode}).';
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        detail = body['error']?['message']?.toString() ?? detail;
      } catch (_) {}
      throw Exception(detail);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>?;
    String? content;
    if (choices != null && choices.isNotEmpty) {
      final firstChoice = choices.first as Map<String, dynamic>;
      final message = firstChoice['message'] as Map<String, dynamic>?;
      content = message?['content']?.toString();
    }
    if (content == null || content.trim().isEmpty) {
      throw Exception('The AI provider returned an empty response.');
    }
    return content.trim();
  }
}
