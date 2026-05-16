// Defines the data model for messages within the AI study buddy chat.

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'role': isUser ? 'user' : 'model',
      'text': text,
    };
  }
}
