import 'package:muslim_app/services/gemini_service.dart';

class ChatRepository {
  final GeminiService _geminiService;

  // Constructor terima GeminiService
  ChatRepository(this._geminiService);

  // Method untuk kirim pesan ke AI
  Future<String> sendMessage(String message) async {
    try {
      return await _geminiService.getResponse(message);
    } catch (e) {
      return 'Error: $e';
    }
  }
}
