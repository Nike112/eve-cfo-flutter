class HistoricalData {
  final String date;
  final double revenue;
  final int customers;
  final int newCustomers;
  final int churnedCustomers;
  final double arpu;
  final double churnRate;
  final double cac;

  HistoricalData({
    required this.date,
    required this.revenue,
    required this.customers,
    this.newCustomers = 0,
    this.churnedCustomers = 0,
    this.arpu = 0,
    this.churnRate = 0,
    this.cac = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'revenue': revenue,
      'customers': customers,
      'newCustomers': newCustomers,
      'churnedCustomers': churnedCustomers,
      'arpu': arpu,
      'churnRate': churnRate,
      'cac': cac,
    };
  }

  factory HistoricalData.fromJson(Map<String, dynamic> json) {
    return HistoricalData(
      date: json['date'] as String,
      revenue: (json['revenue'] as num).toDouble(),
      customers: json['customers'] as int,
      newCustomers: json['newCustomers'] as int? ?? 0,
      churnedCustomers: json['churnedCustomers'] as int? ?? 0,
      arpu: (json['arpu'] as num?)?.toDouble() ?? 0,
      churnRate: (json['churnRate'] as num?)?.toDouble() ?? 0,
      cac: (json['cac'] as num?)?.toDouble() ?? 0,
    );
  }
}
