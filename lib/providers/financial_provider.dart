import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/financial_inputs.dart';
import '../models/chat_message.dart';
import '../services/cfo_chat_service.dart';

class FinancialProvider extends ChangeNotifier {
  FinancialInputs? _inputs;
  bool _hasBeenSaved = false;
  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  FinancialInputs? get inputs => _inputs;
  bool get hasBeenSaved => _hasBeenSaved;
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  FinancialProvider() {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final inputsJson = prefs.getString('financial_inputs');
      final messagesJson = prefs.getString('chat_messages');
      
      if (inputsJson != null) {
        _inputs = FinancialInputs.fromJson(jsonDecode(inputsJson));
        _hasBeenSaved = true;
      }
      
      if (messagesJson != null) {
        final List<dynamic> messagesList = jsonDecode(messagesJson);
        _messages = messagesList.map((m) => ChatMessage.fromJson(m)).toList();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading from storage: $e');
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (_inputs != null) {
        await prefs.setString('financial_inputs', jsonEncode(_inputs!.toJson()));
      }
      
      await prefs.setString('chat_messages', jsonEncode(
        _messages.map((m) => m.toJson()).toList()
      ));
    } catch (e) {
      debugPrint('Error saving to storage: $e');
    }
  }

  void setInputs(FinancialInputs inputs) {
    _inputs = inputs;
    _hasBeenSaved = true;
    notifyListeners();
    _saveToStorage();
  }

  void clearInputs() {
    _inputs = null;
    _hasBeenSaved = false;
    notifyListeners();
    _saveToStorage();
  }

  void setHasBeenSaved(bool value) {
    _hasBeenSaved = value;
    notifyListeners();
  }

  void addMessage(ChatMessage message) {
    _messages.add(message);
    notifyListeners();
    _saveToStorage();
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
    _saveToStorage();
  }

  void updateMessage(String id, ChatMessage updatedMessage) {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index != -1) {
      _messages[index] = updatedMessage;
      notifyListeners();
      _saveToStorage();
    }
  }

  void removeMessage(String id) {
    _messages.removeWhere((m) => m.id == id);
    notifyListeners();
    _saveToStorage();
  }

  Future<void> sendChatMessage(String message) async {
    // Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: message,
    );
    addMessage(userMessage);

    // Add thinking message
    final thinkingId = '${DateTime.now().millisecondsSinceEpoch + 1}';
    final thinkingMessage = ChatMessage(
      id: thinkingId,
      role: 'assistant',
      content: 'Thinking...',
      isThinking: true,
    );
    addMessage(thinkingMessage);

    _isLoading = true;
    notifyListeners();

    try {
      // Use CFO Chat Service which handles API keys and formulas
      final response = await CFOChatService.sendMessage(
        message,
        businessData: _inputs,
      );

      // Remove thinking message
      removeMessage(thinkingId);

      // Add assistant response
      final assistantMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        role: 'assistant',
        content: response.explanation,
        forecastData: response.responseType == 'forecast' ? response : null,
      );
      addMessage(assistantMessage);
    } catch (e) {
      // Remove thinking message
      removeMessage(thinkingId);

      // Add error message
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        role: 'assistant',
        content: 'I apologize, but I encountered an error. Please try again.',
      );
      addMessage(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
