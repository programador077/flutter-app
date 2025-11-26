import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';
import '../models/category.dart';
import '../models/currency.dart';
import '../utils/currency_formatter.dart';
import '../theme/app_theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, double> _categoryExpenses = {};
  double _totalExpenses = 0;
  bool _isLoading = true;
  DateTime _selectedMonth = DateTime.now();
  Currency _currency = Currencies.ars;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final currency = await PreferencesService.instance.getSelectedCurrency();
    setState(() {
      _currency = currency;
    });
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);
    
    final db = DatabaseService.instance;
    final expenses = await db.getCategoryExpenses(_selectedMonth);
    final monthlyExpense = await db.getMonthlyExpense(_selectedMonth);
    
    setState(() {
      _categoryExpenses = expenses;
      _totalExpenses = monthlyExpense;
      _isLoading = false;
    });
  }

  Color _getCategoryColor(String categoryName) {
    final category = DefaultCategories.allCategories.firstWhere(
      (cat) => cat.name == categoryName,
      orElse: () => DefaultCategories.allCategories.last,
    );
    return category.color;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Statistics',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: _selectMonth,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('MMMM yyyy').format(_selectedMonth),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textGray,
                          ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Total expenses card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppTheme.expenseGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Expenses',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            CurrencyFormatter.format(_totalExpenses, _currency),
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(
                                  color: Colors.white,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    if (_categoryExpenses.isNotEmpty) ...[
                      Text(
                        'Spending by Category',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24),
                      
                      // Pie chart
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(
                            sections: _buildPieChartSections(),
                            sectionsSpace: 2,
                            centerSpaceRadius: 60,
                            borderData: FlBorderData(show: false),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Category breakdown
                      ..._categoryExpenses.entries.map(
                        (entry) => _buildCategoryItem(
                          entry.key,
                          entry.value,
                        ),
                      ),
                    ] else
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 60),
                            Icon(
                              Icons.pie_chart_outline,
                              size: 100,
                              color: AppTheme.textGray,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No expenses this month',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: AppTheme.textGray,
                                  ),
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

  List<PieChartSectionData> _buildPieChartSections() {
    return _categoryExpenses.entries.map((entry) {
      final percentage = (entry.value / _totalExpenses) * 100;
      final color = _getCategoryColor(entry.key);
      
      return PieChartSectionData(
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        color: color,
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildCategoryItem(String categoryName, double amount) {
    final percentage = (amount / _totalExpenses) * 100;
    final color = _getCategoryColor(categoryName);
    
    final category = DefaultCategories.allCategories.firstWhere(
      (cat) => cat.name == categoryName,
      orElse: () => DefaultCategories.allCategories.last,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category.icon,
                    color: color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${percentage.toStringAsFixed(1)}% of total',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyFormatter.format(amount, _currency),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: AppTheme.cardLight,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectMonth() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );
    
    if (date != null) {
      setState(() {
        _selectedMonth = date;
      });
      _loadStatistics();
    }
  }
}
