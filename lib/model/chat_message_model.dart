class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  // Constructor utama dengan named parameters
  ChatMessage({required this.text, required this.isUser, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();

  // Factory constructor untuk pesan USER
  factory ChatMessage.user(String text) {
    return ChatMessage(text: text, isUser: true);
  }

  // Factory constructor untuk pesan BOT
  factory ChatMessage.bot(String text) {
    return ChatMessage(text: text, isUser: false);
  }
}
