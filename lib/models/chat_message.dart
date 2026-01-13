import 'forecast_output.dart';

class ChatMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String content;
  final bool isThinking;
  final ForecastOutput? forecastData;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.isThinking = false,
    this.forecastData,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'content': content,
      'isThinking': isThinking,
      'forecastData': forecastData?.toJson(),
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      isThinking: json['isThinking'] as bool? ?? false,
      forecastData: json['forecastData'] != null
          ? ForecastOutput.fromJson(json['forecastData'] as Map<String, dynamic>)
          : null,
    );
  }

  ChatMessage copyWith({
    String? id,
    String? role,
    String? content,
    bool? isThinking,
    ForecastOutput? forecastData,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      isThinking: isThinking ?? this.isThinking,
      forecastData: forecastData ?? this.forecastData,
    );
  }
}
