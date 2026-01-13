class FinancialInputs {
  // Large Customers
  final int? largeCustomers;
  final double? revPerLargeCustomer;
  final int? salesExecutives;
  final int? salesExecutivesAddedPerMonth;
  final double? salesConversionPerExec;
  final int? avgSalesCycleMonths;
  final int? rampUpPeriodMonths;
  final double? largeCustomerChurn;
  final double? largeCustomerGrossMargin;

  // Small-Medium Customers
  final int? smallMediumCustomers;
  final double? revPerSmallMediumCustomer;
  final double? marketingSpend;
  final double? cac;
  final double? conversionRate;
  final double? smCustomerChurn;
  final double? smCustomerGrossMargin;

  // Company-wide
  final double? operatingExpenses;
  
  // Cash Flow & Profitability
  final double? cashInBank;
  final double? operatingExpenseGrowthRate;
  final double? grossMarginRate;

  FinancialInputs({
    this.largeCustomers,
    this.revPerLargeCustomer,
    this.salesExecutives,
    this.salesExecutivesAddedPerMonth,
    this.salesConversionPerExec,
    this.avgSalesCycleMonths,
    this.rampUpPeriodMonths,
    this.largeCustomerChurn,
    this.largeCustomerGrossMargin,
    this.smallMediumCustomers,
    this.revPerSmallMediumCustomer,
    this.marketingSpend,
    this.cac,
    this.conversionRate,
    this.smCustomerChurn,
    this.smCustomerGrossMargin,
    this.operatingExpenses,
    this.cashInBank,
    this.operatingExpenseGrowthRate,
    this.grossMarginRate,
  });

  Map<String, dynamic> toJson() {
    return {
      'largeCustomers': largeCustomers,
      'revPerLargeCustomer': revPerLargeCustomer,
      'salesExecutives': salesExecutives,
      'salesExecutivesAddedPerMonth': salesExecutivesAddedPerMonth,
      'salesConversionPerExec': salesConversionPerExec,
      'avgSalesCycleMonths': avgSalesCycleMonths,
      'rampUpPeriodMonths': rampUpPeriodMonths,
      'largeCustomerChurn': largeCustomerChurn,
      'largeCustomerGrossMargin': largeCustomerGrossMargin,
      'smallMediumCustomers': smallMediumCustomers,
      'revPerSmallMediumCustomer': revPerSmallMediumCustomer,
      'marketingSpend': marketingSpend,
      'cac': cac,
      'conversionRate': conversionRate,
      'smCustomerChurn': smCustomerChurn,
      'smCustomerGrossMargin': smCustomerGrossMargin,
      'operatingExpenses': operatingExpenses,
      'cashInBank': cashInBank,
      'operatingExpenseGrowthRate': operatingExpenseGrowthRate,
      'grossMarginRate': grossMarginRate,
    };
  }

  factory FinancialInputs.fromJson(Map<String, dynamic> json) {
    return FinancialInputs(
      largeCustomers: json['largeCustomers'] as int?,
      revPerLargeCustomer: (json['revPerLargeCustomer'] as num?)?.toDouble(),
      salesExecutives: json['salesExecutives'] as int?,
      salesExecutivesAddedPerMonth: json['salesExecutivesAddedPerMonth'] as int?,
      salesConversionPerExec: (json['salesConversionPerExec'] as num?)?.toDouble(),
      avgSalesCycleMonths: json['avgSalesCycleMonths'] as int?,
      rampUpPeriodMonths: json['rampUpPeriodMonths'] as int?,
      largeCustomerChurn: (json['largeCustomerChurn'] as num?)?.toDouble(),
      largeCustomerGrossMargin: (json['largeCustomerGrossMargin'] as num?)?.toDouble(),
      smallMediumCustomers: json['smallMediumCustomers'] as int?,
      revPerSmallMediumCustomer: (json['revPerSmallMediumCustomer'] as num?)?.toDouble(),
      marketingSpend: (json['marketingSpend'] as num?)?.toDouble(),
      cac: (json['cac'] as num?)?.toDouble(),
      conversionRate: (json['conversionRate'] as num?)?.toDouble(),
      smCustomerChurn: (json['smCustomerChurn'] as num?)?.toDouble(),
      smCustomerGrossMargin: (json['smCustomerGrossMargin'] as num?)?.toDouble(),
      operatingExpenses: (json['operatingExpenses'] as num?)?.toDouble(),
      cashInBank: (json['cashInBank'] as num?)?.toDouble(),
      operatingExpenseGrowthRate: (json['operatingExpenseGrowthRate'] as num?)?.toDouble(),
      grossMarginRate: (json['grossMarginRate'] as num?)?.toDouble(),
    );
  }
}
