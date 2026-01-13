import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/financial_inputs.dart';
import '../models/forecast_output.dart';

class CFOChatService {
  // Kept for compatibility, but no external API is called anymore.
  static const String _apiKey = 'LOCAL_MODE_NO_API';
  
  static void setApiKey(String key) {
    // Ignored - using hardcoded key for hackathon
  }
  
  static String? get apiKey => _apiKey;

  /// Main method to send a message to the CFO chatbot
  /// Now works 100% offline using dashboard inputs + pre‑defined prompts.
  static Future<ForecastOutput> sendMessage(
    String message, {
    FinancialInputs? businessData,
    String context = 'chat',
  }) async {
    return await _generateOfflineResponse(
      message,
      businessData: businessData,
      context: context,
    );
  }

  /// OLD: Direct Gemini API call (no longer used, kept for reference).
  static Future<ForecastOutput> _sendMessageDirect(
    String message, {
    FinancialInputs? businessData,
  }) async {
    try {
      // This method is no longer called. We keep a friendly message in case it is.
      return ForecastOutput(
        responseType: 'answer',
        explanation:
            'I am currently running in local offline mode, without connecting to Gemini. All answers are generated directly from your dashboard inputs and built‑in CFO prompts.',
      );
    } catch (e) {
      debugPrint('Error in CFO Chat Service: $e');
      return ForecastOutput(
        responseType: 'answer',
        explanation:
            'I ran into a technical issue talking to Gemini. Please try again in a moment.',
      );
    }
  }

  /// Use Next.js backend (legacy, no longer used)
  static Future<ForecastOutput> _sendMessageToBackend(
    String message, {
    FinancialInputs? businessData,
    String context = 'chat',
  }) async {
    try {
      // Use Next.js backend - it handles Gemini API with proper error handling
      const baseUrl = 'http://localhost:3000/api';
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
      return ForecastOutput(
        responseType: 'answer',
        explanation:
            'I am running fully locally now and don\'t use the external server. Please ask your question again – I will answer based only on your dashboard inputs.',
      );
    }
  }

  /// NEW: Offline response generator using pre‑defined prompts + dashboard inputs.
  static Future<ForecastOutput> _generateOfflineResponse(
    String message, {
    FinancialInputs? businessData,
    String context = 'chat',
  }) async {
    final lower = message.toLowerCase();

    // If no business data, ask user to fill dashboard first.
    if (businessData == null) {
      return ForecastOutput(
        responseType: 'answer',
        explanation:
            'To give you a useful CFO-style answer, I need your company inputs from the dashboard first. '
            'Please fill in customers, revenue per customer, operating expenses, cash in bank, and (optionally) churn, CAC, and gross margin. '
            'Once that is saved, ask me questions like:\n'
            '- \"What is my MRR and ARR?\"\n'
            '- \"How many months of runway do I have?\"\n'
            '- \"Is my burn rate healthy?\"\n'
            '- \"What is my CAC payback and LTV?\"',
      );
    }

    // Basic derived metrics from dashboard.
    final large = (businessData.largeCustomers ?? 0).toDouble();
    final revLarge = (businessData.revPerLargeCustomer ?? 0).toDouble();
    final sm = (businessData.smallMediumCustomers ?? 0).toDouble();
    final revSm = (businessData.revPerSmallMediumCustomer ?? 0).toDouble();
    final opex = (businessData.operatingExpenses ?? 0).toDouble();
    final cash = (businessData.cashInBank ?? 0).toDouble();
    final cac = (businessData.cac ?? 0).toDouble();
    final churnLarge = (businessData.largeCustomerChurn ?? 0).toDouble();
    final churnSm = (businessData.smCustomerChurn ?? 0).toDouble();
    final grossMarginRate = (businessData.grossMarginRate ?? 0).toDouble();

    final mrr = large * revLarge + sm * revSm;
    final arr = mrr * 12;
    final grossProfit = mrr * grossMarginRate;
    final burn = (opex - grossProfit);
    final hasPositiveBurn = burn > 0;
    final runwayMonths =
        hasPositiveBurn && burn > 0 ? cash / burn.clamp(1, double.infinity) : double.infinity;

    String formatMoney(double v) =>
        v.abs() >= 1e9 ? '\$${(v / 1e9).toStringAsFixed(1)}B' :
        v.abs() >= 1e6 ? '\$${(v / 1e6).toStringAsFixed(1)}M' :
        v.abs() >= 1e3 ? '\$${(v / 1e3).toStringAsFixed(1)}k' :
        '\$${v.toStringAsFixed(0)}';

    String formatPercent(double v) => '${v.toStringAsFixed(1)}%';

    // Pre‑defined prompt families / intents.
    if (lower.contains('mrr') || lower.contains('monthly recurring')) {
      final buffer = StringBuffer();
      buffer.writeln('Here\'s how your **Monthly Recurring Revenue (MRR)** looks:');
      buffer.writeln();
      buffer.writeln('- Large customers: ${large.toStringAsFixed(0)} × ${formatMoney(revLarge)} = ${formatMoney(large * revLarge)}');
      buffer.writeln('- Small/medium customers: ${sm.toStringAsFixed(0)} × ${formatMoney(revSm)} = ${formatMoney(sm * revSm)}');
      buffer.writeln();
      buffer.writeln('**Total MRR ≈ ${formatMoney(mrr)}**');
      buffer.writeln();
      buffer.writeln('MRR is the core driver of SaaS health. As you tweak customer counts or ARPU on the dashboard, this number will move and I can re-evaluate your situation.');
      return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
    }

    if (lower.contains('arr') || lower.contains('annual recurring')) {
      final buffer = StringBuffer();
      buffer.writeln('Your **Annual Recurring Revenue (ARR)** is simply MRR × 12.');
      buffer.writeln();
      buffer.writeln('- MRR ≈ ${formatMoney(mrr)}');
      buffer.writeln('- ARR ≈ ${formatMoney(arr)}');
      buffer.writeln();
      buffer.writeln('ARR is the headline growth metric most investors look at. The faster this grows (without burning unsustainably), the healthier your SaaS business generally is.');
      return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
    }

    if (lower.contains('burn') || lower.contains('runway') || lower.contains('cash')) {
      final buffer = StringBuffer();
      buffer.writeln('Let\'s look at your **burn rate and runway** based on the dashboard inputs:');
      buffer.writeln();
      buffer.writeln('- Monthly recurring revenue (MRR): ${formatMoney(mrr)}');
      buffer.writeln('- Gross margin rate: ${formatPercent(grossMarginRate * 100)}');
      buffer.writeln('- Gross profit ≈ ${formatMoney(grossProfit)} per month');
      buffer.writeln('- Operating expenses ≈ ${formatMoney(opex)} per month');
      buffer.writeln();
      if (hasPositiveBurn) {
        buffer.writeln('**Net burn ≈ ${formatMoney(burn)} per month** (you\'re burning cash).');
        buffer.writeln('Cash in bank: ${formatMoney(cash)}');
        if (runwayMonths.isFinite) {
          buffer.writeln('Estimated **runway ≈ ${runwayMonths.toStringAsFixed(1)} months** at the current burn rate.');
        }
        buffer.writeln();
        buffer.writeln('To extend runway, you can either grow high-margin revenue (improve MRR or gross margin), or tighten operating expenses, or both.');
      } else {
        buffer.writeln('Right now you\'re roughly **cash-flow breakeven or positive**, since gross profit covers operating expenses.');
        buffer.writeln('Cash in bank: ${formatMoney(cash)} (this is a safety buffer rather than fuel for burn).');
        buffer.writeln();
        buffer.writeln('This is a healthy place to be; you can choose to reinvest more aggressively into growth while watching that you don\'t flip into an unhealthy burn.');
      }
      return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
    }

    if (lower.contains('churn')) {
      final buffer = StringBuffer();
      buffer.writeln('Here\'s how your **churn profile** looks:');
      buffer.writeln();
      buffer.writeln('- Large customer annual churn: ${formatPercent(churnLarge)}');
      buffer.writeln('- Small/medium customer monthly churn: ${formatPercent(churnSm)}');
      buffer.writeln();
      buffer.writeln('High churn means you\'re constantly leaking revenue and need to over-invest in acquisition just to stand still. ');
      buffer.writeln('For SaaS, long-term success usually requires pushing both large and small/medium churn down over time, especially before scaling spend on acquisition.');
      return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
    }

    if (lower.contains('cac') || lower.contains('ltv') || lower.contains('payback')) {
      final buffer = StringBuffer();
      buffer.writeln('Let\'s talk **CAC, LTV and payback** using your dashboard inputs.');
      buffer.writeln();
      buffer.writeln('- Customer Acquisition Cost (CAC): ${formatMoney(cac)} per new customer (as entered).');
      if (revSm > 0) {
        final smGross = revSm * grossMarginRate;
        final paybackMonths = smGross > 0 ? cac / smGross : double.infinity;
        buffer.writeln('- Small/medium ARPU: ${formatMoney(revSm)} / month');
        buffer.writeln('- Gross profit per S/M customer: ${formatMoney(smGross)} / month');
        if (paybackMonths.isFinite) {
          buffer.writeln('- **CAC payback period ≈ ${paybackMonths.toStringAsFixed(1)} months** for a S/M customer.');
        }
      }
      buffer.writeln();
      buffer.writeln('Shorter payback (ideally < 12 months, often < 18 months for enterprise) usually indicates a much more scalable go-to-market engine.');
      return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
    }

    if (lower.contains('summary') ||
        lower.contains('overview') ||
        lower.contains('health') ||
        lower.contains('how are we doing') ||
        lower.contains('how am i doing')) {
      final buffer = StringBuffer();
      buffer.writeln('Here\'s a quick **CFO-style health summary** of your SaaS business:');
      buffer.writeln();
      buffer.writeln('- MRR: ${formatMoney(mrr)}');
      buffer.writeln('- ARR: ${formatMoney(arr)}');
      buffer.writeln('- Gross margin: ${formatPercent(grossMarginRate * 100)}');
      buffer.writeln('- Operating expenses: ${formatMoney(opex)} / month');
      buffer.writeln('- Cash in bank: ${formatMoney(cash)}');
      buffer.writeln('- Large customer churn (annual): ${formatPercent(churnLarge)}');
      buffer.writeln('- S/M customer churn (monthly): ${formatPercent(churnSm)}');
      buffer.writeln();
      if (hasPositiveBurn) {
        buffer.writeln('You are currently **burning about ${formatMoney(burn)} per month**, giving you roughly '
            '${runwayMonths.isFinite ? runwayMonths.toStringAsFixed(1) : 'N/A'} months of runway at constant spend and revenue.');
      } else {
        buffer.writeln('You appear to be **roughly breakeven or cash-flow positive**, which is a strong foundation.');
      }
      buffer.writeln();
      buffer.writeln('From a CFO lens I would next look at:\n'
          '- Can we grow high-margin revenue faster without exploding CAC?\n'
          '- Can we bring churn down, especially for high-value cohorts?\n'
          '- Is our current burn/runway acceptable given our growth ambition?');
      return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
    }

    // Default: generic CFO conversation grounded in inputs.
    final contextSummary = _formatBusinessDataContext(businessData);
    final buffer = StringBuffer();
    buffer.writeln('I\'ll answer based on your current dashboard inputs as a CFO‑style assistant.');
    buffer.writeln();
    buffer.writeln('**Your current business snapshot:**');
    buffer.writeln(contextSummary);
    buffer.writeln();
    buffer.writeln('At a high level:');
    buffer.writeln('- MRR ≈ ${formatMoney(mrr)} (ARR ≈ ${formatMoney(arr)})');
    buffer.writeln('- Gross profit ≈ ${formatMoney(grossProfit)} per month at your current gross margin');
    if (hasPositiveBurn) {
      buffer.writeln('- Net burn ≈ ${formatMoney(burn)} per month, with around '
          '${runwayMonths.isFinite ? runwayMonths.toStringAsFixed(1) : 'N/A'} months of runway.');
    } else {
      buffer.writeln('- You look close to breakeven or cash‑flow positive given your current inputs.');
    }
    buffer.writeln();
    buffer.writeln('Now, regarding your question:\n\"$message\"\n'
        'I would interpret this in the context of your revenue, costs, churn and CAC, and then think about levers like pricing, packaging, upsell, expansion, and spend efficiency. '
        'Try asking something specific like \"How can I improve my runway?\", \"Is my burn rate healthy?\" or \"What does my churn imply for growth?\" and I\'ll walk through it in more detail.');

    return ForecastOutput(responseType: 'answer', explanation: buffer.toString());
  }

  /// Build comprehensive CFO prompt
  static String _buildCFOPrompt(
    String userQuery,
    Map<String, dynamic> formulas,
    String businessContext,
  ) {
    return '''You are EVE, a highly intelligent and experienced AI CFO (Chief Financial Officer) specializing in SaaS businesses. You have deep expertise in financial modeling, forecasting, unit economics, and strategic financial planning.

**YOUR PERSONALITY:**
- Professional yet approachable
- Data-driven and analytical
- Proactive in providing insights
- Clear and concise in explanations
- Always ready to help with financial questions

**CRITICAL RULES:**
1. ALWAYS respond in natural, conversational language
2. NEVER return JSON or structured data in chat responses
3. NEVER show tables in chat - direct users to Forecast tab for detailed data
4. Use the financial formulas knowledge base for ALL calculations
5. Reference specific formulas when explaining calculations
6. Provide actionable business insights, not just numbers

**USER'S QUESTION:** $userQuery

${businessContext.isNotEmpty ? '**CURRENT BUSINESS DATA:**\n$businessContext\n' : ''}

**FINANCIAL FORMULAS KNOWLEDGE BASE:**
${jsonEncode(formulas)}

**YOUR TASK:**
1. Analyze the user's question carefully
2. If they're asking about a financial metric (MRR, ARR, CAC, LTV, churn, etc.):
   - Find the relevant formula in the knowledge base
   - Explain what the metric means
   - Show the calculation using their actual business data if available
   - Provide context on what the number means for their business
   - Compare to industry benchmarks if relevant

3. If they're asking for calculations:
   - Use the exact formulas from the knowledge base
   - Show step-by-step calculation
   - Use their business data if provided
   - Explain what the result means

4. If they're asking for forecasts or projections:
   - Explain the methodology you would use
   - Reference relevant forecasting methods from the knowledge base
   - Direct them to the Forecast tab for detailed tables and charts
   - Provide key insights conversationally

5. If they're asking general financial questions:
   - Use the knowledge base to provide accurate definitions
   - Give practical examples
   - Relate to their business if data is available

6. Always:
   - Be conversational and friendly
   - Use their business data when relevant
   - Provide actionable insights
   - End with a helpful follow-up question or suggestion

**RESPONSE FORMAT:**
- Natural, conversational language
- Clear explanations
- Step-by-step calculations when relevant
- Business insights and recommendations
- NO JSON, NO tables, NO structured data
- Just helpful, human-like responses

Respond now as EVE, the AI CFO:''';
  }

  /// Format business data into readable context
  static String _formatBusinessDataContext(FinancialInputs inputs) {
    final parts = <String>[];
    
    if (inputs.largeCustomers != null) {
      parts.add('Large Customers: ${inputs.largeCustomers}');
    }
    if (inputs.revPerLargeCustomer != null) {
      parts.add("Revenue per Large Customer: \$${inputs.revPerLargeCustomer!.toStringAsFixed(0)}/month");
    }
    if (inputs.smallMediumCustomers != null) {
      parts.add('Small/Medium Customers: ${inputs.smallMediumCustomers}');
    }
    if (inputs.revPerSmallMediumCustomer != null) {
      parts.add("Revenue per S/M Customer: \$${inputs.revPerSmallMediumCustomer!.toStringAsFixed(0)}/month");
    }
    if (inputs.operatingExpenses != null) {
      parts.add("Operating Expenses: \$${inputs.operatingExpenses!.toStringAsFixed(0)}/month");
    }
    if (inputs.cashInBank != null) {
      parts.add("Cash in Bank: \$${inputs.cashInBank!.toStringAsFixed(0)}");
    }
    if (inputs.cac != null) {
      parts.add("Customer Acquisition Cost (CAC): \$${inputs.cac!.toStringAsFixed(0)}");
    }
    if (inputs.largeCustomerChurn != null) {
      parts.add('Large Customer Annual Churn Rate: ${inputs.largeCustomerChurn!.toStringAsFixed(1)}%');
    }
    if (inputs.smCustomerChurn != null) {
      parts.add('S/M Customer Monthly Churn Rate: ${inputs.smCustomerChurn!.toStringAsFixed(1)}%');
    }
    if (inputs.grossMarginRate != null) {
      parts.add('Gross Margin Rate: ${(inputs.grossMarginRate! * 100).toStringAsFixed(1)}%');
    }
    
    return parts.join('\n');
  }

  /// Load financial formulas from assets
  static Future<Map<String, dynamic>> _loadFinancialFormulas() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/financial-formulas.json');
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error loading financial formulas: $e');
      return {};
    }
  }
}
