import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/financial_provider.dart';
import '../models/prediction_result.dart';
import '../services/ml_predictor.dart';
import '../models/historical_data.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  List<PredictionResult>? _predictions;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateForecast();
  }

  void _generateForecast() async {
    setState(() => _isGenerating = true);

    try {
      final provider = Provider.of<FinancialProvider>(context, listen: false);
      final inputs = provider.inputs;

      if (inputs == null) {
        setState(() => _isGenerating = false);
        return;
      }

      // Generate historical data from inputs
      final historicalData = _generateHistoricalData(inputs);

      // Generate predictions
      final request = PredictionRequest(
        data: historicalData,
        timespan: 12, // 12 months
        predictionType: 'both',
        includeScenarios: true,
        includeExternalFactors: true,
        cashFlowInputs: inputs.operatingExpenses != null
            ? {
                'cashInBank': inputs.cashInBank ?? 500000,
                'operatingExpenses': inputs.operatingExpenses!,
                'operatingExpenseGrowthRate': inputs.operatingExpenseGrowthRate ?? 0.05,
                'grossMarginRate': inputs.grossMarginRate ?? 0.70,
                'includeCashFlowProjections': true,
              }
            : null,
      );

      final predictions = MLPredictor.predict(request);
      setState(() {
        _predictions = predictions;
        _isGenerating = false;
      });
    } catch (e) {
      setState(() => _isGenerating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating forecast: $e')),
        );
      }
    }
  }

  List<HistoricalData> _generateHistoricalData(dynamic inputs) {
    final historicalData = <HistoricalData>[];
    final currentDate = DateTime.now();

    // Generate 24 months of historical data
    for (int i = 23; i >= 0; i--) {
      final dataDate = DateTime(currentDate.year, currentDate.month - i, 1);
      final monthsBack = 23 - i;
      final growthFactor = 0.95 * (23 - monthsBack) / 23; // Gradual growth

      final largeCustomers = ((inputs.largeCustomers ?? 0) * (1 - growthFactor)).round();
      final smallCustomers = ((inputs.smallMediumCustomers ?? 0) * (1 - growthFactor)).round();

      final revenue = (largeCustomers * (inputs.revPerLargeCustomer ?? 16500)) +
          (smallCustomers * (inputs.revPerSmallMediumCustomer ?? 3000));

      historicalData.add(HistoricalData(
        date: dataDate.toIso8601String().split('T')[0],
        revenue: revenue,
        customers: largeCustomers + smallCustomers,
      ));
    }

    return historicalData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.grey[900],
        child: SafeArea(
          child: _isGenerating
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Generating forecast...', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                )
              : _predictions == null || _predictions!.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.trending_up, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            'No forecast data available',
                            style: TextStyle(color: Colors.grey, fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Please save inputs in Dashboard first',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _generateForecast,
                            child: const Text('Generate Forecast'),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Financial Forecast',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              ElevatedButton.icon(
                                onPressed: _generateForecast,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Refresh'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Charts
                          Row(
                            children: [
                              Expanded(
                                child: _buildChartCard(
                                  'Revenue Forecast',
                                  _predictions!.map((p) => p.revenue).toList(),
                                  Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildChartCard(
                                  'Customer Forecast',
                                  _predictions!.map((p) => p.customers.toDouble()).toList(),
                                  Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Prediction Table
                          _buildPredictionTable(),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildChartCard(String title, List<double> values, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: _ChartPainter(values, color),
              child: Container(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionTable() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detailed Predictions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey[700]),
              dataRowColor: MaterialStateProperty.resolveWith((states) {
                return states.contains(MaterialState.selected)
                    ? Colors.grey[600]
                    : Colors.grey[800];
              }),
              columns: const [
                DataColumn(label: Text('Date', style: TextStyle(color: Colors.white))),
                DataColumn(label: Text('Revenue', style: TextStyle(color: Colors.white)), numeric: true),
                DataColumn(label: Text('Customers', style: TextStyle(color: Colors.white)), numeric: true),
                DataColumn(label: Text('Confidence', style: TextStyle(color: Colors.white)), numeric: true),
                DataColumn(label: Text('Method', style: TextStyle(color: Colors.white))),
              ],
              rows: _predictions!.map((prediction) {
                final date = DateTime.parse(prediction.date);
                return DataRow(
                  cells: [
                    DataCell(Text(
                      '${date.month}/${date.year}',
                      style: const TextStyle(color: Colors.white70),
                    )),
                    DataCell(Text(
                      '\$${prediction.revenue.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.white70),
                    )),
                    DataCell(Text(
                      prediction.customers.toString(),
                      style: const TextStyle(color: Colors.white70),
                    )),
                    DataCell(Text(
                      '${prediction.confidence.toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.white70),
                    )),
                    DataCell(Text(
                      prediction.method,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  final Color color;

  _ChartPainter(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;
    final stepX = size.width / (values.length - 1);
    final stepY = range > 0 ? size.height / range : 0;

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = size.height - ((values[i] - minValue) * stepY);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw points
    final pointPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = size.height - ((values[i] - minValue) * stepY);
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.color != color;
  }
}
