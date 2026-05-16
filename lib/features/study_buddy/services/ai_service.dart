// Handles communication with the AI backend for the study buddy feature.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/services/api_service.dart';
import '../models/chat_message.dart';

class AiService {
  static Future<String> sendMessage(String text, List<ChatMessage> history) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/ai/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': text,
          'history': history.map((msg) => msg.toJson()).toList(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['reply'];
        } else {
          return "I'm sorry, I ran into an error: ${data['message']}";
        }
      } else {
        return "Server error: ${response.statusCode}";
      }
    } catch (e) {
      return "Connection error. Please check your internet connection.";
    }
  }
}
