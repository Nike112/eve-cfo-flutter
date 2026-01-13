import 'dart:math';
import '../models/historical_data.dart';
import '../models/prediction_result.dart';

class PredictionRequest {
  final List<HistoricalData> data;
  final int timespan; // months
  final String predictionType; // 'revenue', 'customers', or 'both'
  final bool includeScenarios;
  final bool includeExternalFactors;
  final Map<String, dynamic>? externalFactors;
  final Map<String, dynamic>? cashFlowInputs;

  PredictionRequest({
    required this.data,
    required this.timespan,
    required this.predictionType,
    this.includeScenarios = true,
    this.includeExternalFactors = true,
    this.externalFactors,
    this.cashFlowInputs,
  });
}

class MLPredictor {
  static const List<int> _neuralNetworkHiddenLayers = [64, 32, 16];
  static const double _learningRate = 0.001;
  static const int _epochs = 100;

  static const Map<String, double> _ensembleWeights = {
    'linear': 0.2,
    'exponential': 0.2,
    'movingAverage': 0.15,
    'arima': 0.15,
    'neuralNetwork': 0.2,
    'lstm': 0.1,
  };

  static List<PredictionResult> predict(PredictionRequest request) {
    final data = request.data;
    final timespan = request.timespan;
    final predictionType = request.predictionType;

    if (data.length < 3) {
      throw Exception('Need at least 3 data points for predictions');
    }

    final predictions = <PredictionResult>[];
    final lastDate = DateTime.parse(data[data.length - 1].date);

    // Preprocess data
    final preprocessedData = _preprocessData(data);

    // Calculate trends
    final revenueTrend = _calculateAdvancedTrend(
        preprocessedData.map((d) => d.revenue).toList());
    final customerTrend = _calculateAdvancedTrend(
        preprocessedData.map((d) => d.customers.toDouble()).toList());

    // Calculate seasonality
    final revenueSeasonality =
        _calculateAdvancedSeasonality(preprocessedData.map((d) => d.revenue).toList());
    final customerSeasonality =
        _calculateAdvancedSeasonality(preprocessedData.map((d) => d.customers.toDouble()).toList());

    // Calculate volatility
    final revenueVolatility =
        _calculateVolatility(preprocessedData.map((d) => d.revenue).toList());
    final customerVolatility =
        _calculateVolatility(preprocessedData.map((d) => d.customers.toDouble()).toList());

    // Calculate momentum
    final revenueMomentum =
        _calculateMomentum(preprocessedData.map((d) => d.revenue).toList());
    final customerMomentum =
        _calculateMomentum(preprocessedData.map((d) => d.customers.toDouble()).toList());

    // Calculate confidence
    final confidence = _calculateAdvancedConfidence(preprocessedData);

    for (int i = 1; i <= timespan; i++) {
      final predictionDate = DateTime(
        lastDate.year,
        lastDate.month + i,
        lastDate.day,
      );

      double revenue = 0;
      int customers = 0;
      String method = '';

      if (predictionType == 'revenue' || predictionType == 'both') {
        final result = _ensembleRevenuePrediction(
          preprocessedData,
          i,
          revenueTrend,
          revenueSeasonality,
          revenueVolatility,
          revenueMomentum,
        );
        revenue = result['value'] as double;
        method = result['method'] as String;
      }

      if (predictionType == 'customers' || predictionType == 'both') {
        final result = _ensembleCustomerPrediction(
          preprocessedData,
          i,
          customerTrend,
          customerSeasonality,
          customerVolatility,
          customerMomentum,
        );
        customers = result['value'] as int;
        method = method.isEmpty
            ? result['method'] as String
            : '$method + ${result['method']}';
      }

      // Calculate dynamic confidence
      final dynamicConfidence = _calculateDynamicConfidence(
        confidence,
        i,
        timespan,
        preprocessedData,
      );

      // Calculate confidence intervals
      final revenueRange = _calculateConfidenceInterval(revenue, dynamicConfidence);
      final customerRange = _calculateConfidenceInterval(
        customers.toDouble(),
        dynamicConfidence,
      );

      // Generate scenarios if requested
      Scenarios? scenarios;
      if (request.includeScenarios) {
        scenarios = _generateScenarios(
          preprocessedData,
          i,
          revenueTrend,
          customerTrend,
          revenueSeasonality,
          customerSeasonality,
          request.externalFactors,
        );
      }

      // Calculate risk factors
      final riskFactors = _identifyRiskFactors(
        preprocessedData,
        i,
        dynamicConfidence,
        request.externalFactors,
      );

      // Calculate external factors impact
      ExternalFactors? externalFactorsImpact;
      if (request.includeExternalFactors && request.externalFactors != null) {
        externalFactorsImpact = _calculateExternalFactorsImpact(
          request.externalFactors!,
          i,
        );
      }

      // Calculate cash flow metrics
      CashFlowMetrics? cashFlowMetrics;
      if (request.cashFlowInputs != null &&
          request.cashFlowInputs!['includeCashFlowProjections'] == true) {
        cashFlowMetrics = _calculateCashFlowMetrics(
          revenue,
          customers,
          i,
          request.cashFlowInputs!,
          preprocessedData,
        );
      }

      predictions.add(PredictionResult(
        date: predictionDate.toIso8601String().split('T')[0],
        revenue: revenue.roundToDouble(),
        customers: customers,
        confidence: dynamicConfidence.clamp(0, 100),
        method: method.isEmpty ? 'Ensemble ML' : method,
        revenueRange: RevenueRange(
          optimistic: revenueRange['optimistic'] as double,
          pessimistic: revenueRange['pessimistic'] as double,
        ),
        customerRange: CustomerRange(
          optimistic: customerRange['optimistic'] as int,
          pessimistic: customerRange['pessimistic'] as int,
        ),
        scenarios: scenarios,
        riskFactors: riskFactors,
        externalFactors: externalFactorsImpact,
        cashFlow: cashFlowMetrics,
      ));
    }

    return predictions;
  }

  // Data preprocessing
  static List<HistoricalData> _preprocessData(List<HistoricalData> data) {
    final revenues = data.map((d) => d.revenue).toList();
    final customers = data.map((d) => d.customers).toList();

    final cleanRevenues = _removeOutliers(revenues);
    final cleanCustomers = _removeOutliers(customers.map((c) => c.toDouble()).toList());

    final smoothedRevenues = _applySmoothing(cleanRevenues);
    final smoothedCustomers = _applySmoothing(cleanCustomers);

    return List.generate(data.length, (index) {
      return HistoricalData(
        date: data[index].date,
        revenue: smoothedRevenues[index] ?? data[index].revenue,
        customers: (smoothedCustomers[index] ?? data[index].customers.toDouble()).round(),
        newCustomers: data[index].newCustomers,
        churnedCustomers: data[index].churnedCustomers,
        arpu: data[index].arpu,
        churnRate: data[index].churnRate,
        cac: data[index].cac,
      );
    });
  }

  static List<double> _removeOutliers(List<double> values) {
    if (values.length < 4) return values;

    final sorted = List<double>.from(values)..sort();
    final q1 = sorted[(sorted.length * 0.25).floor()];
    final q3 = sorted[(sorted.length * 0.75).floor()];
    final iqr = q3 - q1;
    final lowerBound = q1 - 1.5 * iqr;
    final upperBound = q3 + 1.5 * iqr;

    return values.map((v) => v.clamp(lowerBound, upperBound)).toList();
  }

  static List<double> _applySmoothing(List<double> values) {
    if (values.length < 3) return values;

    final smoothed = List<double>.from(values);
    for (int i = 1; i < values.length - 1; i++) {
      smoothed[i] = (values[i - 1] + values[i] + values[i + 1]) / 3;
    }
    return smoothed;
  }

  // Advanced trend calculation
  static double _calculateAdvancedTrend(List<double> values) {
    if (values.length < 2) return 0;

    final n = values.length;
    final x = List.generate(n, (i) => i.toDouble());
    final y = values;

    // Weight recent data more heavily
    final weights = List.generate(n, (i) => pow(1.1, i).toDouble());

    double weightedSumX = 0, weightedSumY = 0, weightedSumXY = 0, weightedSumXX = 0, totalWeight = 0;

    for (int i = 0; i < n; i++) {
      final w = weights[i];
      weightedSumX += w * x[i];
      weightedSumY += w * y[i];
      weightedSumXY += w * x[i] * y[i];
      weightedSumXX += w * x[i] * x[i];
      totalWeight += w;
    }

    final slope = (totalWeight * weightedSumXY - weightedSumX * weightedSumY) /
        (totalWeight * weightedSumXX - weightedSumX * weightedSumX);
    return slope;
  }

  // Advanced seasonality calculation
  static List<double> _calculateAdvancedSeasonality(List<double> values) {
    if (values.length < 12) return List.filled(12, 0.0);

    final monthlySeasonality = _calculateMonthlySeasonality(values);
    final quarterlySeasonality = _calculateQuarterlySeasonality(values);

    return List.generate(12, (index) {
      final quarterly = quarterlySeasonality[(index / 3).floor()];
      return (monthlySeasonality[index] * 0.7) + (quarterly * 0.3);
    });
  }

  static List<double> _calculateMonthlySeasonality(List<double> values) {
    final monthlyAverages = List.filled(12, 0.0);
    final monthlyCounts = List.filled(12, 0);

    for (int i = 0; i < values.length; i++) {
      final month = i % 12;
      monthlyAverages[month] += values[i];
      monthlyCounts[month]++;
    }

    final overallAverage = values.reduce((a, b) => a + b) / values.length;

    return List.generate(12, (index) {
      if (monthlyCounts[index] > 0) {
        return (monthlyAverages[index] / monthlyCounts[index]) / overallAverage - 1;
      }
      return 0.0;
    });
  }

  static List<double> _calculateQuarterlySeasonality(List<double> values) {
    final quarterlyAverages = List.filled(4, 0.0);
    final quarterlyCounts = List.filled(4, 0);

    for (int i = 0; i < values.length; i++) {
      final quarter = ((i % 12) / 3).floor();
      quarterlyAverages[quarter] += values[i];
      quarterlyCounts[quarter]++;
    }

    final overallAverage = values.reduce((a, b) => a + b) / values.length;

    return List.generate(4, (index) {
      if (quarterlyCounts[index] > 0) {
        return (quarterlyAverages[index] / quarterlyCounts[index]) / overallAverage - 1;
      }
      return 0.0;
    });
  }

  // Volatility calculation
  static double _calculateVolatility(List<double> values) {
    if (values.length < 2) return 0;

    final returns = <double>[];
    for (int i = 1; i < values.length; i++) {
      if (values[i - 1] > 0) {
        returns.add((values[i] - values[i - 1]) / values[i - 1]);
      }
    }

    if (returns.isEmpty) return 0;

    final mean = returns.reduce((a, b) => a + b) / returns.length;
    final variance = returns.map((r) => pow(r - mean, 2)).reduce((a, b) => a + b) / returns.length;

    return sqrt(variance);
  }

  // Momentum calculation
  static double _calculateMomentum(List<double> values) {
    if (values.length < 4) return 0;

    final recent = values.sublist(values.length - 3);
    final older = values.length >= 6 ? values.sublist(values.length - 6, values.length - 3) : [];

    if (older.isEmpty) return 0;

    final recentAvg = recent.reduce((a, b) => a + b) / recent.length;
    final olderAvg = older.reduce((a, b) => a + b) / older.length;

    return (recentAvg - olderAvg) / olderAvg;
  }

  // Ensemble prediction methods
  static Map<String, dynamic> _ensembleRevenuePrediction(
    List<HistoricalData> data,
    int monthsAhead,
    double trend,
    List<double> seasonality,
    double volatility,
    double momentum,
  ) {
    final lastRevenue = data[data.length - 1].revenue;
    final lastDate = DateTime.parse(data[data.length - 1].date);
    final predictionDate = DateTime(lastDate.year, lastDate.month + monthsAhead, lastDate.day);

    // Linear prediction
    double linearPrediction = lastRevenue + (trend * monthsAhead);
    final month = predictionDate.month - 1;
    final seasonalFactor = seasonality[month];
    linearPrediction = linearPrediction * (1 + seasonalFactor);

    // Exponential prediction
    final growthRate = _calculateGrowthRate(data.map((d) => d.revenue).toList());
    final momentumAdjustedGrowth = growthRate + (momentum * 0.5);
    final exponentialPrediction = lastRevenue * pow(1 + momentumAdjustedGrowth, monthsAhead);

    // Moving average prediction
    final recentValues = data.length >= 6
        ? data.sublist(data.length - 6).map((d) => d.revenue).toList()
        : data.map((d) => d.revenue).toList();
    final movingAvg = recentValues.reduce((a, b) => a + b) / recentValues.length;
    final random = Random();
    final volatilityAdjustment = 1 + (volatility * 0.1 * (random.nextDouble() - 0.5));
    final movingAvgPrediction = movingAvg * pow(1 + growthRate, monthsAhead) * volatilityAdjustment;

    // ARIMA-like prediction
    final arimaPrediction = _calculateARIMAPrediction(data.map((d) => d.revenue).toList(), monthsAhead);

    // Neural Network prediction
    final neuralNetworkPrediction =
        _calculateNeuralNetworkPrediction(data.map((d) => d.revenue).toList(), monthsAhead);

    // LSTM-like prediction
    final lstmPrediction = _calculateLSTMPrediction(data.map((d) => d.revenue).toList(), monthsAhead);

    // Ensemble
    final ensembleValue = (linearPrediction * _ensembleWeights['linear']!) +
        (exponentialPrediction * _ensembleWeights['exponential']!) +
        (movingAvgPrediction * _ensembleWeights['movingAverage']!) +
        (arimaPrediction * _ensembleWeights['arima']!) +
        (neuralNetworkPrediction * _ensembleWeights['neuralNetwork']!) +
        (lstmPrediction * _ensembleWeights['lstm']!);

    return {
      'value': ensembleValue.clamp(0, double.infinity),
      'method': 'Advanced Ensemble (Linear+Exp+MA+ARIMA+NN+LSTM)',
    };
  }

  static Map<String, dynamic> _ensembleCustomerPrediction(
    List<HistoricalData> data,
    int monthsAhead,
    double trend,
    List<double> seasonality,
    double volatility,
    double momentum,
  ) {
    final lastCustomers = data[data.length - 1].customers;
    final lastDate = DateTime.parse(data[data.length - 1].date);
    final predictionDate = DateTime(lastDate.year, lastDate.month + monthsAhead, lastDate.day);

    // Similar to revenue prediction
    double linearPrediction = lastCustomers + (trend * monthsAhead);
    final month = predictionDate.month - 1;
    final seasonalFactor = seasonality[month];
    linearPrediction = linearPrediction * (1 + seasonalFactor);

    final growthRate = _calculateGrowthRate(data.map((d) => d.customers.toDouble()).toList());
    final momentumAdjustedGrowth = growthRate + (momentum * 0.3);
    final exponentialPrediction = lastCustomers * pow(1 + momentumAdjustedGrowth, monthsAhead);

    final recentValues = data.length >= 6
        ? data.sublist(data.length - 6).map((d) => d.customers.toDouble()).toList()
        : data.map((d) => d.customers.toDouble()).toList();
    final movingAvg = recentValues.reduce((a, b) => a + b) / recentValues.length;
    final movingAvgPrediction = movingAvg * pow(1 + growthRate, monthsAhead);

    final arimaPrediction =
        _calculateARIMAPrediction(data.map((d) => d.customers.toDouble()).toList(), monthsAhead);
    final neuralNetworkPrediction =
        _calculateNeuralNetworkPrediction(data.map((d) => d.customers.toDouble()).toList(), monthsAhead);
    final lstmPrediction =
        _calculateLSTMPrediction(data.map((d) => d.customers.toDouble()).toList(), monthsAhead);

    final ensembleValue = (linearPrediction * _ensembleWeights['linear']!) +
        (exponentialPrediction * _ensembleWeights['exponential']!) +
        (movingAvgPrediction * _ensembleWeights['movingAverage']!) +
        (arimaPrediction * _ensembleWeights['arima']!) +
        (neuralNetworkPrediction * _ensembleWeights['neuralNetwork']!) +
        (lstmPrediction * _ensembleWeights['lstm']!);

    return {
      'value': ensembleValue.clamp(0, double.infinity).round(),
      'method': 'Advanced Ensemble (Linear+Exp+MA+ARIMA+NN+LSTM)',
    };
  }

  // Helper methods
  static double _calculateGrowthRate(List<double> values) {
    if (values.length < 2) return 0;

    final firstValue = values[0];
    final lastValue = values[values.length - 1];
    final periods = values.length - 1;

    if (firstValue <= 0) return 0;

    return pow(lastValue / firstValue, 1 / periods) - 1;
  }

  static double _calculateARIMAPrediction(List<double> values, int periods) {
    if (values.length < 3) return values[values.length - 1];

    // Calculate first differences
    final firstDiff = <double>[];
    for (int i = 1; i < values.length; i++) {
      firstDiff.add(values[i] - values[i - 1]);
    }

    // Calculate second differences
    final secondDiff = <double>[];
    for (int i = 1; i < firstDiff.length; i++) {
      secondDiff.add(firstDiff[i] - firstDiff[i - 1]);
    }

    final lastValue = values[values.length - 1];
    final lastFirstDiff = firstDiff.isNotEmpty ? firstDiff[firstDiff.length - 1] : 0;
    final lastSecondDiff = secondDiff.isNotEmpty ? secondDiff[secondDiff.length - 1] : 0;

    double prediction = lastValue;
    for (int i = 0; i < periods; i++) {
      prediction += lastFirstDiff + (lastSecondDiff * (i + 1));
    }

    return prediction.clamp(0, double.infinity);
  }

  static double _calculateNeuralNetworkPrediction(List<double> values, int periods) {
    if (values.length < 5) return values[values.length - 1];

    // Simplified neural network
    final features = _extractFeatures(values);
    final hidden1 = _neuralNetworkLayer(features, _neuralNetworkHiddenLayers[0]);
    final hidden2 = _neuralNetworkLayer(hidden1, _neuralNetworkHiddenLayers[1]);
    final output = _neuralNetworkLayer(hidden2, 1);

    final prediction = _applyActivation(output[0], 'relu');
    final lastValue = values[values.length - 1];

    return (lastValue * (1 + prediction * periods * 0.1)).clamp(0, double.infinity);
  }

  static double _calculateLSTMPrediction(List<double> values, int periods) {
    if (values.length < 6) return values[values.length - 1];

    final windowSize = min(6, values.length - 1);
    final recentWindow = values.sublist(values.length - windowSize);

    double weightedSum = 0;
    double totalWeight = 0;

    for (int i = 0; i < recentWindow.length; i++) {
      final weight = exp(-i * 0.2);
      weightedSum += recentWindow[i] * weight;
      totalWeight += weight;
    }

    final lstmOutput = weightedSum / totalWeight;
    final trend = _calculateAdvancedTrend(recentWindow);

    return (lstmOutput + (trend * periods)).clamp(0, double.infinity);
  }

  static List<double> _extractFeatures(List<double> values) {
    final features = <double>[];

    final recent = values.length >= 3 ? values.sublist(values.length - 3) : values;
    final mean = recent.reduce((a, b) => a + b) / recent.length;
    final std = sqrt(recent.map((val) => pow(val - mean, 2)).reduce((a, b) => a + b) / recent.length);

    features.add((recent[recent.length - 1] - mean) / (std > 0 ? std : 1));
    features.add(_calculateAdvancedTrend(values));
    features.add(_calculateVolatility(values));
    features.add(_calculateMomentum(values));

    return features;
  }

  static List<double> _neuralNetworkLayer(List<double> inputs, int outputSize) {
    final outputs = <double>[];

    for (int i = 0; i < outputSize; i++) {
      double sum = 0;
      for (int j = 0; j < inputs.length; j++) {
        final weight = sin(i * j + i) * 0.5;
        sum += inputs[j] * weight;
      }
      outputs.add(sum);
    }

    return outputs;
  }

  static double _applyActivation(double value, String activation) {
    switch (activation) {
      case 'relu':
        return value > 0 ? value : 0;
      case 'sigmoid':
        return 1 / (1 + exp(-value));
      case 'tanh':
        return (exp(value) - exp(-value)) / (exp(value) + exp(-value)); // tanh implementation
      default:
        return value;
    }
  }

  // Confidence calculations
  static double _calculateAdvancedConfidence(List<HistoricalData> data) {
    double confidence = 100;

    if (data.length < 6) {
      confidence -= 25;
    } else if (data.length < 12) {
      confidence -= 15;
    } else if (data.length < 24) {
      confidence -= 5;
    }

    final revenues = data.map((d) => d.revenue).toList();
    final customers = data.map((d) => d.customers.toDouble()).toList();

    final revenueVariance = _calculateVariance(revenues);
    final customerVariance = _calculateVariance(customers);

    final revenueMean = revenues.reduce((a, b) => a + b) / revenues.length;
    final customerMean = customers.reduce((a, b) => a + b) / customers.length;

    final revenueCV = sqrt(revenueVariance) / revenueMean;
    final customerCV = sqrt(customerVariance) / customerMean;

    if (revenueCV > 0.6) {
      confidence -= 20;
    } else if (revenueCV > 0.4) {
      confidence -= 15;
    } else if (revenueCV > 0.2) {
      confidence -= 10;
    }

    if (customerCV > 0.6) {
      confidence -= 15;
    } else if (customerCV > 0.4) {
      confidence -= 10;
    } else if (customerCV > 0.2) {
      confidence -= 5;
    }

    return confidence.clamp(25, 95);
  }

  static double _calculateVariance(List<double> values) {
    final mean = values.reduce((a, b) => a + b) / values.length;
    final squaredDiffs = values.map((value) => pow(value - mean, 2)).toList();
    return squaredDiffs.reduce((a, b) => a + b) / values.length;
  }

  static double _calculateDynamicConfidence(
    double baseConfidence,
    int monthsAhead,
    int totalTimespan,
    List<HistoricalData> data,
  ) {
    final distancePenalty = (monthsAhead / totalTimespan) * 20;
    final revenues = data.map((d) => d.revenue).toList();
    final volatility = _calculateVolatility(revenues);
    final volatilityPenalty = volatility * 10;

    final dataAge = _calculateDataAge(data);
    final recencyBonus = (5 - dataAge).clamp(0, 5);

    final dynamicConfidence = baseConfidence - distancePenalty - volatilityPenalty + recencyBonus;

    return dynamicConfidence.clamp(15, 95);
  }

  static double _calculateDataAge(List<HistoricalData> data) {
    if (data.isEmpty) return 10;

    final lastDate = DateTime.parse(data[data.length - 1].date);
    final now = DateTime.now();
    final monthsDiff = (now.year - lastDate.year) * 12 + (now.month - lastDate.month);

    return monthsDiff.toDouble();
  }

  static Map<String, dynamic> _calculateConfidenceInterval(double value, double confidence) {
    final uncertaintyFactor = (100 - confidence) / 100;
    final range = value * uncertaintyFactor * 0.3;

    return {
      'optimistic': (value + range).roundToDouble(),
      'pessimistic': (value - range).clamp(0, double.infinity).roundToDouble(),
    };
  }

  // Scenario generation
  static Scenarios _generateScenarios(
    List<HistoricalData> data,
    int monthsAhead,
    double revenueTrend,
    double customerTrend,
    List<double> revenueSeasonality,
    List<double> customerSeasonality,
    Map<String, dynamic>? externalFactors,
  ) {
    final lastRevenue = data[data.length - 1].revenue;
    final lastCustomers = data[data.length - 1].customers;

    final realisticRevenue = _predictRevenue(data, monthsAhead, revenueTrend, revenueSeasonality);
    final realisticCustomers =
        _predictCustomers(data, monthsAhead, customerTrend, customerSeasonality);

    final optimisticRevenue = realisticRevenue * 1.25;
    final optimisticCustomers = realisticCustomers * 1.15;

    final pessimisticRevenue = realisticRevenue * 0.75;
    final pessimisticCustomers = realisticCustomers * 0.85;

    return Scenarios(
      optimistic: ScenarioData(
        revenue: optimisticRevenue.roundToDouble(),
        customers: optimisticCustomers.round(),
      ),
      realistic: ScenarioData(
        revenue: realisticRevenue.roundToDouble(),
        customers: realisticCustomers.round(),
      ),
      pessimistic: ScenarioData(
        revenue: pessimisticRevenue.roundToDouble(),
        customers: pessimisticCustomers.round(),
      ),
    );
  }

  static double _predictRevenue(
    List<HistoricalData> data,
    int monthsAhead,
    double trend,
    List<double> seasonality,
  ) {
    final lastRevenue = data[data.length - 1].revenue;
    final lastDate = DateTime.parse(data[data.length - 1].date);
    final predictionDate = DateTime(lastDate.year, lastDate.month + monthsAhead, lastDate.day);

    double prediction = lastRevenue + (trend * monthsAhead);
    final month = predictionDate.month - 1;
    final seasonalFactor = seasonality[month];
    prediction = prediction * (1 + seasonalFactor);

    final growthRate = _calculateGrowthRate(data.map((d) => d.revenue).toList());
    prediction = prediction * pow(1 + growthRate, monthsAhead);

    return prediction.clamp(0, double.infinity);
  }

  static double _predictCustomers(
    List<HistoricalData> data,
    int monthsAhead,
    double trend,
    List<double> seasonality,
  ) {
    final lastCustomers = data[data.length - 1].customers;
    final lastDate = DateTime.parse(data[data.length - 1].date);
    final predictionDate = DateTime(lastDate.year, lastDate.month + monthsAhead, lastDate.day);

    double prediction = lastCustomers + (trend * monthsAhead);
    final month = predictionDate.month - 1;
    final seasonalFactor = seasonality[month];
    prediction = prediction * (1 + seasonalFactor);

    final growthRate = _calculateGrowthRate(data.map((d) => d.customers.toDouble()).toList());
    prediction = prediction * pow(1 + growthRate, monthsAhead);

    return prediction.clamp(0, double.infinity);
  }

  // Risk factors
  static List<String> _identifyRiskFactors(
    List<HistoricalData> data,
    int monthsAhead,
    double confidence,
    Map<String, dynamic>? externalFactors,
  ) {
    final riskFactors = <String>[];

    if (data.length < 6) {
      riskFactors.add('Limited historical data (< 6 months)');
    }
    if (data.length < 12) {
      riskFactors.add('Insufficient data for seasonality analysis');
    }

    if (monthsAhead > 6) {
      riskFactors.add('Long-term prediction (> 6 months)');
    }
    if (monthsAhead > 12) {
      riskFactors.add('Very long-term prediction (> 12 months)');
    }

    if (confidence < 60) {
      riskFactors.add('Low prediction confidence');
    }
    if (confidence < 40) {
      riskFactors.add('Very low prediction confidence');
    }

    final revenues = data.map((d) => d.revenue).toList();
    final volatility = _calculateVolatility(revenues);
    if (volatility > 0.3) {
      riskFactors.add('High revenue volatility');
    }

    if (externalFactors != null) {
      final competitivePressure = (externalFactors['competitivePressure'] as num?)?.toDouble() ?? 0;
      if (competitivePressure > 0.7) {
        riskFactors.add('High competitive pressure');
      }
      final economicIndex = (externalFactors['economicIndex'] as num?)?.toDouble() ?? 1;
      if (economicIndex < 0.6) {
        riskFactors.add('Economic uncertainty');
      }
      final marketGrowth = (externalFactors['marketGrowth'] as num?)?.toDouble() ?? 0;
      if (marketGrowth < 0.05) {
        riskFactors.add('Slow market growth');
      }
    }

    final dataAge = _calculateDataAge(data);
    if (dataAge > 3) {
      riskFactors.add('Outdated historical data');
    }

    return riskFactors;
  }

  // External factors
  static ExternalFactors _calculateExternalFactorsImpact(
    Map<String, dynamic> externalFactors,
    int monthsAhead,
  ) {
    final marketGrowth = (externalFactors['marketGrowth'] as num?)?.toDouble() ?? 0;
    final economicIndex = (externalFactors['economicIndex'] as num?)?.toDouble() ?? 1;
    final competitivePressure = (externalFactors['competitivePressure'] as num?)?.toDouble() ?? 0;

    double seasonality = 0;
    if (externalFactors['seasonality'] != null) {
      final seasonalityList = externalFactors['seasonality'] as List;
      if (seasonalityList.length >= 12) {
        final monthIndex = (DateTime.now().month + monthsAhead - 1) % 12;
        seasonality = (seasonalityList[monthIndex] as num).toDouble();
      }
    }

    return ExternalFactors(
      marketGrowth: marketGrowth * 100,
      economicIndex: economicIndex * 100,
      competitivePressure: competitivePressure * 100,
      seasonality: seasonality * 100,
    );
  }

  // Cash flow metrics
  static CashFlowMetrics _calculateCashFlowMetrics(
    double revenue,
    int customers,
    int monthsAhead,
    Map<String, dynamic> cashFlowInputs,
    List<HistoricalData> historicalData,
  ) {
    final cashInBank = (cashFlowInputs['cashInBank'] as num).toDouble();
    final operatingExpenses = (cashFlowInputs['operatingExpenses'] as num).toDouble();
    final operatingExpenseGrowthRate = (cashFlowInputs['operatingExpenseGrowthRate'] as num).toDouble();
    final grossMarginRate = (cashFlowInputs['grossMarginRate'] as num).toDouble();

    final projectedOperatingExpenses = operatingExpenses * pow(1 + operatingExpenseGrowthRate, monthsAhead);
    final grossProfit = revenue * grossMarginRate;
    final netProfit = grossProfit - projectedOperatingExpenses;
    final burnRate = -netProfit;
    final cashRunway = burnRate > 0 ? cashInBank / burnRate : double.infinity;

    final revenuePerCustomer = revenue / customers.clamp(1, double.infinity);
    final grossProfitPerCustomer = revenuePerCustomer * grossMarginRate;
    final breakEvenPoint = grossProfitPerCustomer > 0
        ? (projectedOperatingExpenses / grossProfitPerCustomer).ceil()
        : 0;

    final grossMargin = revenue > 0 ? (grossProfit / revenue) * 100 : 0;
    final netMargin = revenue > 0 ? (netProfit / revenue) * 100 : 0;

    final cashFlowProjection = _generateCashFlowProjection(
      cashFlowInputs,
      historicalData,
      monthsAhead,
    );

    return CashFlowMetrics(
      burnRate: burnRate.roundToDouble(),
      cashRunway: cashRunway.isInfinite ? double.infinity : (cashRunway * 10).roundToDouble() / 10,
      breakEvenPoint: breakEvenPoint,
      monthlyProfit: netProfit.roundToDouble(),
      grossMargin: (grossMargin * 10).roundToDouble() / 10,
      netMargin: (netMargin * 10).roundToDouble() / 10,
      cashFlowProjection: cashFlowProjection,
    );
  }

  static List<CashFlowProjection> _generateCashFlowProjection(
    Map<String, dynamic> cashFlowInputs,
    List<HistoricalData> historicalData,
    int currentMonth,
  ) {
    final projection = <CashFlowProjection>[];
    final cashInBank = (cashFlowInputs['cashInBank'] as num).toDouble();
    final operatingExpenses = (cashFlowInputs['operatingExpenses'] as num).toDouble();
    final operatingExpenseGrowthRate = (cashFlowInputs['operatingExpenseGrowthRate'] as num).toDouble();
    final grossMarginRate = (cashFlowInputs['grossMarginRate'] as num).toDouble();

    final revenueTrend = _calculateAdvancedTrend(historicalData.map((d) => d.revenue).toList());
    final lastRevenue = historicalData[historicalData.length - 1].revenue;

    double cumulativeCash = cashInBank;

    for (int month = 1; month <= 12; month++) {
      final monthIndex = currentMonth + month;
      final projectedRevenue = lastRevenue + (revenueTrend * monthIndex);
      final projectedExpenses = operatingExpenses * pow(1 + operatingExpenseGrowthRate, monthIndex);
      final grossProfit = projectedRevenue * grossMarginRate;
      final netCashFlow = grossProfit - projectedExpenses;
      cumulativeCash += netCashFlow;

      projection.add(CashFlowProjection(
        month: monthIndex,
        revenue: projectedRevenue.roundToDouble(),
        expenses: projectedExpenses.roundToDouble(),
        netCashFlow: netCashFlow.roundToDouble(),
        cumulativeCash: cumulativeCash.roundToDouble(),
      ));
    }

    return projection;
  }

  // Generate summary
  static String generateSummary(List<PredictionResult> predictions) {
    if (predictions.isEmpty) return 'No predictions available';

    final totalRevenue = predictions.map((p) => p.revenue).reduce((a, b) => a + b);
    final avgConfidence = predictions.map((p) => p.confidence).reduce((a, b) => a + b) / predictions.length;
    final firstPrediction = predictions[0];
    final lastPrediction = predictions[predictions.length - 1];

    final revenueGrowth = ((lastPrediction.revenue - firstPrediction.revenue) / firstPrediction.revenue) * 100;
    final customerGrowth = ((lastPrediction.customers - firstPrediction.customers) / firstPrediction.customers) * 100;

    return '''Prediction Summary:
    • Period: ${firstPrediction.date} to ${lastPrediction.date}
    • Total Revenue: \$${totalRevenue.toStringAsFixed(0)}
    • Revenue Growth: ${revenueGrowth.toStringAsFixed(1)}%
    • Customer Growth: ${customerGrowth.toStringAsFixed(1)}%
    • Average Confidence: ${avgConfidence.toStringAsFixed(1)}%
    • Method: ${firstPrediction.method}''';
  }
}
