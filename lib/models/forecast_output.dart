class ForecastOutput {
  final String responseType; // 'answer' or 'forecast'
  final String explanation;
  final String? forecast;

  ForecastOutput({
    required this.responseType,
    required this.explanation,
    this.forecast,
  });

  Map<String, dynamic> toJson() {
    return {
      'responseType': responseType,
      'explanation': explanation,
      'forecast': forecast,
    };
  }

  factory ForecastOutput.fromJson(Map<String, dynamic> json) {
    return ForecastOutput(
      responseType: json['responseType'] as String,
      explanation: json['explanation'] as String,
      forecast: json['forecast'] as String?,
    );
  }
}
