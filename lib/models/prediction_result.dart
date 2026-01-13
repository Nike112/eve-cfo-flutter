class PredictionResult {
  final String date;
  final double revenue;
  final int customers;
  final double confidence;
  final String method;
  final RevenueRange? revenueRange;
  final CustomerRange? customerRange;
  final Scenarios? scenarios;
  final List<String>? riskFactors;
  final ExternalFactors? externalFactors;
  final CashFlowMetrics? cashFlow;

  PredictionResult({
    required this.date,
    required this.revenue,
    required this.customers,
    required this.confidence,
    required this.method,
    this.revenueRange,
    this.customerRange,
    this.scenarios,
    this.riskFactors,
    this.externalFactors,
    this.cashFlow,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'revenue': revenue,
      'customers': customers,
      'confidence': confidence,
      'method': method,
      'revenueRange': revenueRange?.toJson(),
      'customerRange': customerRange?.toJson(),
      'scenarios': scenarios?.toJson(),
      'riskFactors': riskFactors,
      'externalFactors': externalFactors?.toJson(),
      'cashFlow': cashFlow?.toJson(),
    };
  }

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      date: json['date'] as String,
      revenue: (json['revenue'] as num).toDouble(),
      customers: json['customers'] as int,
      confidence: (json['confidence'] as num).toDouble(),
      method: json['method'] as String,
      revenueRange: json['revenueRange'] != null
          ? RevenueRange.fromJson(json['revenueRange'] as Map<String, dynamic>)
          : null,
      customerRange: json['customerRange'] != null
          ? CustomerRange.fromJson(json['customerRange'] as Map<String, dynamic>)
          : null,
      scenarios: json['scenarios'] != null
          ? Scenarios.fromJson(json['scenarios'] as Map<String, dynamic>)
          : null,
      riskFactors: json['riskFactors'] != null
          ? List<String>.from(json['riskFactors'] as List)
          : null,
      externalFactors: json['externalFactors'] != null
          ? ExternalFactors.fromJson(json['externalFactors'] as Map<String, dynamic>)
          : null,
      cashFlow: json['cashFlow'] != null
          ? CashFlowMetrics.fromJson(json['cashFlow'] as Map<String, dynamic>)
          : null,
    );
  }
}

class RevenueRange {
  final double optimistic;
  final double pessimistic;

  RevenueRange({required this.optimistic, required this.pessimistic});

  Map<String, dynamic> toJson() => {
        'optimistic': optimistic,
        'pessimistic': pessimistic,
      };

  factory RevenueRange.fromJson(Map<String, dynamic> json) => RevenueRange(
        optimistic: (json['optimistic'] as num).toDouble(),
        pessimistic: (json['pessimistic'] as num).toDouble(),
      );
}

class CustomerRange {
  final int optimistic;
  final int pessimistic;

  CustomerRange({required this.optimistic, required this.pessimistic});

  Map<String, dynamic> toJson() => {
        'optimistic': optimistic,
        'pessimistic': pessimistic,
      };

  factory CustomerRange.fromJson(Map<String, dynamic> json) => CustomerRange(
        optimistic: json['optimistic'] as int,
        pessimistic: json['pessimistic'] as int,
      );
}

class Scenarios {
  final ScenarioData optimistic;
  final ScenarioData realistic;
  final ScenarioData pessimistic;

  Scenarios({
    required this.optimistic,
    required this.realistic,
    required this.pessimistic,
  });

  Map<String, dynamic> toJson() => {
        'optimistic': optimistic.toJson(),
        'realistic': realistic.toJson(),
        'pessimistic': pessimistic.toJson(),
      };

  factory Scenarios.fromJson(Map<String, dynamic> json) => Scenarios(
        optimistic: ScenarioData.fromJson(json['optimistic'] as Map<String, dynamic>),
        realistic: ScenarioData.fromJson(json['realistic'] as Map<String, dynamic>),
        pessimistic: ScenarioData.fromJson(json['pessimistic'] as Map<String, dynamic>),
      );
}

class ScenarioData {
  final double revenue;
  final int customers;

  ScenarioData({required this.revenue, required this.customers});

  Map<String, dynamic> toJson() => {
        'revenue': revenue,
        'customers': customers,
      };

  factory ScenarioData.fromJson(Map<String, dynamic> json) => ScenarioData(
        revenue: (json['revenue'] as num).toDouble(),
        customers: json['customers'] as int,
      );
}

class ExternalFactors {
  final double marketGrowth;
  final double economicIndex;
  final double competitivePressure;
  final double seasonality;

  ExternalFactors({
    required this.marketGrowth,
    required this.economicIndex,
    required this.competitivePressure,
    required this.seasonality,
  });

  Map<String, dynamic> toJson() => {
        'marketGrowth': marketGrowth,
        'economicIndex': economicIndex,
        'competitivePressure': competitivePressure,
        'seasonality': seasonality,
      };

  factory ExternalFactors.fromJson(Map<String, dynamic> json) => ExternalFactors(
        marketGrowth: (json['marketGrowth'] as num).toDouble(),
        economicIndex: (json['economicIndex'] as num).toDouble(),
        competitivePressure: (json['competitivePressure'] as num).toDouble(),
        seasonality: (json['seasonality'] as num).toDouble(),
      );
}

class CashFlowMetrics {
  final double burnRate;
  final double cashRunway;
  final int breakEvenPoint;
  final double monthlyProfit;
  final double grossMargin;
  final double netMargin;
  final List<CashFlowProjection> cashFlowProjection;

  CashFlowMetrics({
    required this.burnRate,
    required this.cashRunway,
    required this.breakEvenPoint,
    required this.monthlyProfit,
    required this.grossMargin,
    required this.netMargin,
    required this.cashFlowProjection,
  });

  Map<String, dynamic> toJson() => {
        'burnRate': burnRate,
        'cashRunway': cashRunway,
        'breakEvenPoint': breakEvenPoint,
        'monthlyProfit': monthlyProfit,
        'grossMargin': grossMargin,
        'netMargin': netMargin,
        'cashFlowProjection': cashFlowProjection.map((e) => e.toJson()).toList(),
      };

  factory CashFlowMetrics.fromJson(Map<String, dynamic> json) => CashFlowMetrics(
        burnRate: (json['burnRate'] as num).toDouble(),
        cashRunway: (json['cashRunway'] as num).toDouble(),
        breakEvenPoint: json['breakEvenPoint'] as int,
        monthlyProfit: (json['monthlyProfit'] as num).toDouble(),
        grossMargin: (json['grossMargin'] as num).toDouble(),
        netMargin: (json['netMargin'] as num).toDouble(),
        cashFlowProjection: (json['cashFlowProjection'] as List)
            .map((e) => CashFlowProjection.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CashFlowProjection {
  final int month;
  final double revenue;
  final double expenses;
  final double netCashFlow;
  final double cumulativeCash;

  CashFlowProjection({
    required this.month,
    required this.revenue,
    required this.expenses,
    required this.netCashFlow,
    required this.cumulativeCash,
  });

  Map<String, dynamic> toJson() => {
        'month': month,
        'revenue': revenue,
        'expenses': expenses,
        'netCashFlow': netCashFlow,
        'cumulativeCash': cumulativeCash,
      };

  factory CashFlowProjection.fromJson(Map<String, dynamic> json) => CashFlowProjection(
        month: json['month'] as int,
        revenue: (json['revenue'] as num).toDouble(),
        expenses: (json['expenses'] as num).toDouble(),
        netCashFlow: (json['netCashFlow'] as num).toDouble(),
        cumulativeCash: (json['cumulativeCash'] as num).toDouble(),
      );
}
