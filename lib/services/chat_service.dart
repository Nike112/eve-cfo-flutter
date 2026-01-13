import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/financial_inputs.dart';
import '../models/forecast_output.dart';

class ChatService {
  // Replace with your actual API endpoint
  static const String baseUrl = 'http://localhost:3000/api'; // Update with your Next.js server URL
  
  static Future<ForecastOutput> sendMessage(
    String message, {
    FinancialInputs? businessData,
    String context = 'chat',
  }) async {
    try {
      final url = Uri.parse('$baseUrl/chat');
      
      final body = jsonEncode({
        'message': message,
        'context': context,
        'businessData': businessData?.toJson(),
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return ForecastOutput(
            responseType: data['responseType'] ?? 'answer',
            explanation: data['response'] ?? data['explanation'] ?? '',
            forecast: data['forecastData']?['forecast'],
          );
        } else {
          throw Exception(data['error'] ?? 'Failed to get response');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      // Return error response
      return ForecastOutput(
        responseType: 'answer',
        explanation: 'I apologize, but I encountered an issue processing your request. Please try rephrasing your question or check your connection.',
      );
    }
  }

  // Alternative: Direct Gemini API call (if you want to bypass Next.js)
  static Future<ForecastOutput> sendMessageDirect(
    String message, {
    FinancialInputs? businessData,
    String? apiKey,
  }) async {
    if (apiKey == null) {
      throw Exception('Google AI API key is required');
    }

    try {
      // Load financial formulas
      final formulas = await _loadFinancialFormulas();
      
      // Enhance query with business data
      String enhancedQuery = message;
      if (businessData != null) {
        enhancedQuery = '$message\n\nCurrent Business Data:\n${jsonEncode(businessData.toJson())}';
      }

      // Call Gemini API directly
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=$apiKey'
      );

      final prompt = '''You are EVE, a highly intelligent and empathetic AI financial advisor specializing in SaaS businesses. 

**CRITICAL RULES:**
1. ALWAYS RESPOND IN NATURAL, HUMAN-READABLE TEXT
2. NEVER RETURN JSON OR STRUCTURED DATA IN CHAT RESPONSES
3. NEVER SHOW TABLES IN CHAT - TABLES GO TO FORECAST PAGE ONLY
4. If user asks for forecasts, explain the insights conversationally and direct them to the Forecast tab

**USER QUERY:** $enhancedQuery

**FINANCIAL FORMULAS KNOWLEDGE BASE:** ${jsonEncode(formulas)}

**YOUR TASK:**
1. Analyze the user's query using the financial formulas knowledge base
2. Provide a conversational, helpful response
3. If they're asking for calculations, show the math in text
4. If they're asking for forecasts, explain the insights and direct them to Forecast tab
5. Always be friendly and professional
6. End with a helpful follow-up question

**RESPONSE FORMAT:**
- Use natural language only
- Include calculations when relevant (in text format)
- Provide business insights
- Be conversational and helpful
- NO JSON, NO structured data, NO TABLES - just human-readable text
- For forecasts: explain the key insights and say "Check the Forecast tab for detailed tables"

Respond now:''';

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        
        return ForecastOutput(
          responseType: 'answer',
          explanation: text,
        );
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      return ForecastOutput(
        responseType: 'answer',
        explanation: 'I apologize, but I encountered an error processing your request. Please try again.',
      );
    }
  }

  static Future<Map<String, dynamic>> _loadFinancialFormulas() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/financial-formulas.json');
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      print('Error loading financial formulas: $e');
      return {};
    }
  }
}
