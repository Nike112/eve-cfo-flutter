# CFO Chatbot Setup Guide

## Overview

The EVE CFO chatbot is now fully functional and uses Google Gemini AI directly to provide intelligent financial advice. It integrates with your dashboard inputs and uses the comprehensive financial formulas knowledge base to answer questions.

## Features

✅ **Direct Gemini API Integration** - Uses Google AI API for natural conversations  
✅ **Dashboard Data Integration** - Automatically uses your financial inputs  
✅ **Financial Formulas Knowledge Base** - References formulas from JSON file  
✅ **Conversational AI** - Natural, human-like responses  
✅ **CFO Expertise** - Specialized in SaaS financial metrics and calculations  

## Setup Instructions

### 1. Get Your Google AI API Key

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy your API key

### 2. Configure API Key in App

**Option A: Through Settings Screen**
1. Open the app
2. Tap the Settings icon (⚙️) in the top-right corner or floating action button
3. Paste your API key in the text field
4. Tap "Save API Key"
5. You'll see a green checkmark when saved successfully

**Option B: Programmatically**
The API key is automatically loaded from SharedPreferences on app startup if previously saved.

## How It Works

### 1. **Message Flow**
```
User Question → CFO Chat Service → Gemini API → Financial Formulas + Dashboard Data → Response
```

### 2. **Data Integration**
- The chatbot automatically includes your dashboard inputs in every query
- It uses formulas from `assets/financial-formulas.json`
- Calculations are performed using your actual business data

### 3. **Response Format**
- Natural, conversational language
- Step-by-step calculations when relevant
- Business insights and recommendations
- References to specific formulas
- Industry benchmarks when applicable

## Example Questions You Can Ask

### Financial Metrics
- "What is my MRR?"
- "Calculate my ARR"
- "What's my customer acquisition cost?"
- "How do I calculate LTV?"
- "What's my churn rate?"

### Calculations
- "Calculate my burn rate"
- "What's my cash runway?"
- "How much revenue do I need to break even?"
- "What's my gross margin?"

### Analysis
- "How healthy is my unit economics?"
- "Should I focus on large or small customers?"
- "What's my customer lifetime value?"
- "How does my churn compare to industry standards?"

### Forecasting
- "Generate a 12-month revenue forecast"
- "What's my projected cash flow?"
- "Show me customer growth projections"

## Technical Details

### Files Modified/Created

1. **`lib/services/cfo_chat_service.dart`** (NEW)
   - Main service for chatbot functionality
   - Handles Gemini API calls
   - Formats business data context
   - Loads financial formulas

2. **`lib/screens/settings_screen.dart`** (NEW)
   - UI for API key configuration
   - Stores API key securely

3. **`lib/providers/financial_provider.dart`** (UPDATED)
   - Now uses `CFOChatService` instead of old `ChatService`
   - Automatically includes dashboard inputs

4. **`lib/screens/chat_screen.dart`** (UPDATED)
   - Added settings button
   - Shows API key reminder if not configured
   - Better welcome message

5. **`lib/main.dart`** (UPDATED)
   - Loads API key on startup
   - Added settings screen navigation

### API Configuration

The chatbot uses:
- **Model**: `gemini-2.0-flash-exp`
- **Endpoint**: `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent`
- **Temperature**: 0.7 (balanced creativity/accuracy)
- **Max Tokens**: 2048

### Prompt Engineering

The chatbot uses a comprehensive prompt that:
- Establishes EVE's personality as a CFO
- Includes critical rules (no JSON, no tables in chat)
- Provides financial formulas knowledge base
- Includes current business data context
- Guides the AI to provide conversational, helpful responses

## Troubleshooting

### Chatbot Not Responding

1. **Check API Key**
   - Go to Settings
   - Verify API key is saved (green checkmark)
   - Try saving again

2. **Check Internet Connection**
   - The chatbot requires internet to call Gemini API

3. **Check API Quota**
   - Free tier has rate limits
   - Check [Google AI Studio](https://makersuite.google.com/app/apikey) for quota status

### Generic Responses

If you're getting generic responses:
- Ensure dashboard data is filled in
- Check that `assets/financial-formulas.json` exists
- Verify API key is valid

### Error Messages

**"API Key Required"**
- Set your API key in Settings

**"I couldn't connect to the server"**
- API key might be invalid
- Check internet connection
- Verify API key in Google AI Studio

## Best Practices

1. **Fill Dashboard First**
   - Enter your financial data in the Dashboard tab
   - The chatbot uses this data for calculations

2. **Be Specific**
   - Ask specific questions: "What's my MRR?" vs "Tell me about revenue"
   - Include timeframes: "12-month forecast" vs "forecast"

3. **Use Financial Terms**
   - The chatbot understands SaaS financial terminology
   - Use terms like MRR, ARR, CAC, LTV, churn, burn rate, etc.

4. **Ask Follow-ups**
   - The chatbot ends responses with helpful questions
   - Use these to dive deeper into topics

## Security Notes

- API keys are stored locally using SharedPreferences
- Keys are never sent to any server except Google's Gemini API
- Consider implementing key encryption for production apps

## Next Steps

- Add conversation history persistence
- Implement voice input/output
- Add export functionality for conversations
- Create custom financial templates
- Add multi-language support
