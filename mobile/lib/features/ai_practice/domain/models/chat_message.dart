enum MessageSender { user, ai }

enum MessageSource { speech, text, ai }

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final MessageSource source;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.source,
    required this.timestamp,
  });

  bool get isUser => sender == MessageSender.user;

  bool get isAi => sender == MessageSender.ai;
}
