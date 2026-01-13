import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/financial_provider.dart';
import '../models/financial_inputs.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Large Customers
  final _largeCustomersController = TextEditingController();
  final _revPerLargeCustomerController = TextEditingController(text: '16500');
  final _salesExecutivesController = TextEditingController();
  final _salesExecsAddedController = TextEditingController(text: '1');
  final _conversionPerExecController = TextEditingController(text: '1.5');
  final _salesCycleController = TextEditingController(text: '3');
  final _rampUpController = TextEditingController(text: '3');
  double _largeChurnRate = 10.0;
  double _largeGrossMargin = 70.0;

  // Small/Medium Customers
  final _smallMediumCustomersController = TextEditingController();
  final _revPerSmallMediumController = TextEditingController(text: '3000');
  final _marketingSpendController = TextEditingController();
  final _cacController = TextEditingController(text: '1500');
  double _conversionRate = 45.0;
  double _smChurnRate = 2.0;
  double _smGrossMargin = 70.0;

  // Company-wide
  final _operatingExpensesController = TextEditingController();
  final _cashInBankController = TextEditingController();
  final _operatingExpenseGrowthController = TextEditingController();
  final _grossMarginRateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedInputs();
  }

  void _loadSavedInputs() {
    final provider = Provider.of<FinancialProvider>(context, listen: false);
    final inputs = provider.inputs;
    if (inputs != null) {
      _largeCustomersController.text = inputs.largeCustomers?.toString() ?? '';
      _revPerLargeCustomerController.text = inputs.revPerLargeCustomer?.toString() ?? '16500';
      _salesExecutivesController.text = inputs.salesExecutives?.toString() ?? '';
      _salesExecsAddedController.text = inputs.salesExecutivesAddedPerMonth?.toString() ?? '1';
      _conversionPerExecController.text = inputs.salesConversionPerExec?.toString() ?? '1.5';
      _salesCycleController.text = inputs.avgSalesCycleMonths?.toString() ?? '3';
      _rampUpController.text = inputs.rampUpPeriodMonths?.toString() ?? '3';
      _largeChurnRate = inputs.largeCustomerChurn ?? 10.0;
      _largeGrossMargin = inputs.largeCustomerGrossMargin ?? 70.0;
      
      _smallMediumCustomersController.text = inputs.smallMediumCustomers?.toString() ?? '';
      _revPerSmallMediumController.text = inputs.revPerSmallMediumCustomer?.toString() ?? '3000';
      _marketingSpendController.text = inputs.marketingSpend?.toString() ?? '';
      _cacController.text = inputs.cac?.toString() ?? '1500';
      _conversionRate = inputs.conversionRate ?? 45.0;
      _smChurnRate = inputs.smCustomerChurn ?? 2.0;
      _smGrossMargin = inputs.smCustomerGrossMargin ?? 70.0;
      
      _operatingExpensesController.text = inputs.operatingExpenses?.toString() ?? '';
      _cashInBankController.text = inputs.cashInBank?.toString() ?? '';
      _operatingExpenseGrowthController.text = inputs.operatingExpenseGrowthRate?.toString() ?? '';
      _grossMarginRateController.text = inputs.grossMarginRate?.toString() ?? '';
    }
  }

  void _saveInputs() {
    final provider = Provider.of<FinancialProvider>(context, listen: false);
    
    final inputs = FinancialInputs(
      largeCustomers: int.tryParse(_largeCustomersController.text),
      revPerLargeCustomer: double.tryParse(_revPerLargeCustomerController.text),
      salesExecutives: int.tryParse(_salesExecutivesController.text),
      salesExecutivesAddedPerMonth: int.tryParse(_salesExecsAddedController.text),
      salesConversionPerExec: double.tryParse(_conversionPerExecController.text),
      avgSalesCycleMonths: int.tryParse(_salesCycleController.text),
      rampUpPeriodMonths: int.tryParse(_rampUpController.text),
      largeCustomerChurn: _largeChurnRate,
      largeCustomerGrossMargin: _largeGrossMargin,
      smallMediumCustomers: int.tryParse(_smallMediumCustomersController.text),
      revPerSmallMediumCustomer: double.tryParse(_revPerSmallMediumController.text),
      marketingSpend: double.tryParse(_marketingSpendController.text),
      cac: double.tryParse(_cacController.text),
      conversionRate: _conversionRate,
      smCustomerChurn: _smChurnRate,
      smCustomerGrossMargin: _smGrossMargin,
      operatingExpenses: double.tryParse(_operatingExpensesController.text),
      cashInBank: double.tryParse(_cashInBankController.text),
      operatingExpenseGrowthRate: double.tryParse(_operatingExpenseGrowthController.text),
      grossMarginRate: double.tryParse(_grossMarginRateController.text),
    );

    provider.setInputs(inputs);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inputs saved successfully!')),
    );
  }

  void _clearInputs() {
    _largeCustomersController.clear();
    _revPerLargeCustomerController.text = '16500';
    _salesExecutivesController.clear();
    _salesExecsAddedController.text = '1';
    _conversionPerExecController.text = '1.5';
    _salesCycleController.text = '3';
    _rampUpController.text = '3';
    _largeChurnRate = 10.0;
    _largeGrossMargin = 70.0;
    
    _smallMediumCustomersController.clear();
    _revPerSmallMediumController.text = '3000';
    _marketingSpendController.clear();
    _cacController.text = '1500';
    _conversionRate = 45.0;
    _smChurnRate = 2.0;
    _smGrossMargin = 70.0;
    
    _operatingExpensesController.clear();
    _cashInBankController.clear();
    _operatingExpenseGrowthController.clear();
    _grossMarginRateController.clear();
    
    setState(() {});
    
    final provider = Provider.of<FinancialProvider>(context, listen: false);
    provider.clearInputs();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inputs cleared!')),
    );
  }

  Map<String, String> _calculatePreview() {
    final largeCustomers = int.tryParse(_largeCustomersController.text) ?? 0;
    final revPerLarge = double.tryParse(_revPerLargeCustomerController.text) ?? 0;
    final smallCustomers = int.tryParse(_smallMediumCustomersController.text) ?? 0;
    final revPerSmall = double.tryParse(_revPerSmallMediumController.text) ?? 0;
    
    final largeRevenue = largeCustomers * revPerLarge;
    final smallRevenue = smallCustomers * revPerSmall;
    final totalRevenue = largeRevenue + smallRevenue;
    
    return {
      'Paying Large Customers': largeCustomers.toString(),
      'Paying Small/Medium Customers': smallCustomers.toString(),
      'Preliminary Large Customer Revenue': '\$${largeRevenue.toStringAsFixed(0)}',
      'Preliminary Small/Medium Customer Revenue': '\$${smallRevenue.toStringAsFixed(0)}',
      'Total Preliminary Revenue': '\$${totalRevenue.toStringAsFixed(0)}',
    };
  }

  @override
  void dispose() {
    _largeCustomersController.dispose();
    _revPerLargeCustomerController.dispose();
    _salesExecutivesController.dispose();
    _salesExecsAddedController.dispose();
    _conversionPerExecController.dispose();
    _salesCycleController.dispose();
    _rampUpController.dispose();
    _smallMediumCustomersController.dispose();
    _revPerSmallMediumController.dispose();
    _marketingSpendController.dispose();
    _cacController.dispose();
    _operatingExpensesController.dispose();
    _cashInBankController.dispose();
    _operatingExpenseGrowthController.dispose();
    _grossMarginRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _calculatePreview();
    
    return Scaffold(
      body: Container(
        color: Colors.grey[900],
        child: SafeArea(
          child: Row(
            children: [
              // Main Content
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Large Customers Card
                        _buildCard(
                          title: 'Large Customers (Enterprise Sales)',
                          children: [
                            _buildInputRow([
                              _buildTextField('Starting Large Customers', 'e.g., 10', _largeCustomersController),
                              _buildTextField('Revenue per Large Customer (\$/mo)', '', _revPerLargeCustomerController, isCurrency: false),
                            ]),
                            _buildInputRow([
                              _buildTextField('Starting Sales Executives', 'e.g., 5', _salesExecutivesController),
                              _buildTextField('Sales Execs Added per Month', '', _salesExecsAddedController),
                            ]),
                            _buildInputRow([
                              _buildTextField('Conversion per Exec/Month', '', _conversionPerExecController),
                              _buildTextField('Sales Cycle (Months)', '', _salesCycleController),
                              _buildTextField('Ramp-Up (Months)', '', _rampUpController),
                            ]),
                            _buildSlider('Annual Churn Rate (%)', _largeChurnRate, 0, 100, (v) => setState(() => _largeChurnRate = v)),
                            _buildSlider('Gross Margin Rate (%)', _largeGrossMargin, 0, 100, (v) => setState(() => _largeGrossMargin = v)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Small/Medium Customers Card
                        _buildCard(
                          title: 'Small & Medium Customers (Marketing-Led)',
                          children: [
                            _buildInputRow([
                              _buildTextField('Starting S/M Customers', 'e.g., 200', _smallMediumCustomersController),
                              _buildTextField('Revenue per S/M Customer (\$/mo)', '', _revPerSmallMediumController),
                            ]),
                            _buildInputRow([
                              _buildTextField('Monthly Marketing Spend (\$)', 'e.g., 10000', _marketingSpendController),
                              _buildTextField('Customer Acquisition Cost (CAC) (\$)', '', _cacController),
                            ]),
                            _buildSlider('Conversion Rate (Demo to Paying) (%)', _conversionRate, 0, 100, (v) => setState(() => _conversionRate = v)),
                            _buildSlider('Monthly Churn Rate (%)', _smChurnRate, 0, 100, (v) => setState(() => _smChurnRate = v)),
                            _buildSlider('Gross Margin Rate (%)', _smGrossMargin, 0, 100, (v) => setState(() => _smGrossMargin = v)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Company-wide Card
                        _buildCard(
                          title: 'Company-Wide',
                          children: [
                            _buildInputRow([
                              _buildTextField('Operating Expenses (\$/mo)', '', _operatingExpensesController),
                              _buildTextField('Cash in Bank (\$)', '', _cashInBankController),
                            ]),
                            _buildInputRow([
                              _buildTextField('Operating Expense Growth Rate (%)', '', _operatingExpenseGrowthController),
                              _buildTextField('Gross Margin Rate (%)', '', _grossMarginRateController),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Action Buttons
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _saveInputs,
                              icon: const Icon(Icons.save),
                              label: const Text('Save Inputs'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              onPressed: _clearInputs,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Clear Inputs'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Preview Sidebar
              Container(
                width: 300,
                color: Colors.grey[800],
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preview',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    ...preview.entries.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entry.value,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 24),
                    const Text(
                      'This is a preliminary calculation based on the starting customer numbers provided.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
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
          ...children,
        ],
      ),
    );
  }

  Widget _buildInputRow(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: children.map((child) => Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: child,
        ))).toList(),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {bool isCurrency = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[600]),
            filled: true,
            fillColor: Colors.grey[700],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label - ${value.toStringAsFixed(0)}%',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            label: '${value.toStringAsFixed(0)}%',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
