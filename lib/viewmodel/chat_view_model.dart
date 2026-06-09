import 'package:flutter/material.dart';
import 'dart:async';
import '../model/chat_message_model.dart';
import '../repository/chat_repository.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _chatRepository;
  final List<ChatMessage> _messages = [];
  final ScrollController scrollController = ScrollController();

  bool _isLoading = false;
  bool _isTyping = false; // INDIKATOR SEDANG MENGETIK
  String? _errorMessage;
  Timer? _typingTimer;

  ChatViewModel(this._chatRepository);

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  String? get errorMessage => _errorMessage;

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _errorMessage = null;

    // Tambah pesan user
    _messages.add(ChatMessage(text: text, isUser: true));
    _scrollToBottom();
    notifyListeners();

    // TAMPILKAN TYPING INDICATOR
    _isTyping = true;
    notifyListeners();

    try {
      // Simulasi delay untuk efek mengetik (500ms)
      await Future.delayed(const Duration(milliseconds: 500));

      // Panggil API
      final response = await _chatRepository.sendMessage(text);

      // HILANGKAN TYPING INDICATOR
      _isTyping = false;
      notifyListeners();

      // Tambah pesan AI
      _messages.add(ChatMessage(text: response, isUser: false));
      _scrollToBottom();
    } catch (e) {
      _isTyping = false;
      _errorMessage = e.toString();
      notifyListeners();

      _messages.add(
        ChatMessage(
          text: '❌ Maaf, terjadi kesalahan. Silakan coba lagi.',
          isUser: false,
        ),
      );
      _scrollToBottom();
    } finally {
      // Pastikan typing indicator hilang
      _isTyping = false;
      notifyListeners();
    }
  }

  // VERSI DENGAN EFEK MENGETIK PER KARAKTER (OPSIONAL)
  Future<void> sendMessageWithTypingEffect(String text) async {
    if (text.trim().isEmpty) return;

    _errorMessage = null;

    _messages.add(ChatMessage(text: text, isUser: true));
    _scrollToBottom();
    notifyListeners();

    try {
      final response = await _chatRepository.sendMessage(text);

      // TAMPILKAN TYPING INDICATOR
      _isTyping = true;
      notifyListeners();

      // SIMULASI EFEK MENGETIK PER KARAKTER
      String currentText = '';
      for (int i = 0; i < response.length; i++) {
        await Future.delayed(
          const Duration(milliseconds: 30),
        ); // Kecepatan mengetik
        currentText += response[i];

        if (i == 0) {
          // Hapus typing indicator saat karakter pertama muncul
          _isTyping = false;
          _messages.add(ChatMessage(text: currentText, isUser: false));
        } else {
          // Update pesan terakhir
          _messages.last = ChatMessage(text: currentText, isUser: false);
        }
        _scrollToBottom();
        notifyListeners();
      }
    } catch (e) {
      _isTyping = false;
      _errorMessage = e.toString();
      notifyListeners();

      _messages.add(
        ChatMessage(
          text: '❌ Maaf, terjadi kesalahan. Silakan coba lagi.',
          isUser: false,
        ),
      );
      _scrollToBottom();
    }
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    scrollController.dispose();
    super.dispose();
  }
}
