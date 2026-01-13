# EVE - AI CFO Assistant (Flutter)

This is the Flutter version of the AI Automated CFO Agent application. All core chatbot functionality has been preserved from the Next.js version.

## Features

- **AI Chat Interface**: Conversational AI powered by Google Gemini
- **Financial Formulas Knowledge Base**: Comprehensive CFO formulas and calculations
- **ML Predictions**: Advanced ensemble ML models for financial forecasting
- **Excel/CSV Parsing**: Upload and parse historical business data
- **State Management**: Persistent storage of inputs and chat history

## Core Components

### Models
- `FinancialInputs`: Business data inputs
- `ChatMessage`: Chat message structure
- `ForecastOutput`: AI response structure
- `HistoricalData`: Historical business data
- `PredictionResult`: ML prediction results

### Services
- `ChatService`: Handles API communication with AI
- `MLPredictor`: Advanced ML prediction algorithms
- `ExcelParser`: Parses Excel/CSV files

### Providers
- `FinancialProvider`: State management for app data

## Setup

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Update the API endpoint in `lib/services/chat_service.dart`:
```dart
static const String baseUrl = 'http://your-nextjs-server:3000/api';
```

Or use direct Gemini API by providing your API key:
```dart
await ChatService.sendMessageDirect(
  message,
  businessData: inputs,
  apiKey: 'YOUR_GOOGLE_AI_API_KEY',
);
```

3. Run the app:
```bash
flutter run
```

## Architecture

The app maintains the same core functionality as the Next.js version:
- Same financial formulas knowledge base
- Same ML prediction algorithms
- Same chat interface logic
- Same data structures

UI is minimal as requested - focus is on core functionality preservation.

## Notes

- The app connects to your Next.js backend by default
- You can also use direct Gemini API calls by modifying `ChatService`
- All JSON files (financial-formulas.json, prediction-formulas.json) are in the assets folder
- State is persisted using SharedPreferences
