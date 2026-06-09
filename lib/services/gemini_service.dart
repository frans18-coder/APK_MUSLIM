import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  final GenerativeModel _model;

  GeminiService({required String apiKey}) // ← Ubah ke named parameter
    : _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        systemInstruction: Content.text(
          'Kamu adalah asisten Muslim yang ramah dan membantu. '
          'Kamu hanya menjawab pertanyaan seputar Islam, seperti: '
          'Al-Quran, hadits, doa, jadwal shalat, puasa, zakat, haji, '
          'dan ibadah lainnya. Jika ditanya di luar topik, tolak dengan sopan '
          'dan arahkan ke topik Islam. Gunakan bahasa Indonesia yang baik dan santun.',
        ),
      );

  Future<String> getResponse(String prompt) async {
    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? 'Maaf, saya tidak bisa menjawab pertanyaan Anda.';
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }
}
