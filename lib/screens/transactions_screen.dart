import 'package:flutter/material.dart';
import '../models/transaction.dart' as model;
import '../models/currency.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';
import '../widgets/transaction_card.dart';
import '../theme/app_theme.dart';

class TransactionsScreen extends StatefulWidget {
  final VoidCallback? onUpdate;

  const TransactionsScreen({Key? key, this.onUpdate}) : super(key: key);

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<model.Transaction> _transactions = [];
  List<model.Transaction> _filteredTransactions = [];
  bool _isLoading = true;
  String _filterType = 'all'; // all, income, expense
  Currency _currency = Currencies.ars;

  @override
  void initState() {
    super.initState();
    _loadCurrencyAndTransactions();
  }

  Future<void> _loadCurrencyAndTransactions() async {
    final currency = await PreferencesService.instance.getSelectedCurrency();
    setState(() {
      _currency = currency;
    });
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    
    final db = DatabaseService.instance;
    final transactions = await db.getAllTransactions();
    
    setState(() {
      _transactions = transactions;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    if (_filterType == 'all') {
      _filteredTransactions = _transactions;
    } else if (_filterType == 'income') {
      _filteredTransactions = _transactions
          .where((t) => t.type == model.TransactionType.income)
          .toList();
    } else {
      _filteredTransactions = _transactions
          .where((t) => t.type == model.TransactionType.expense)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transactions',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 16),
                  
                  // Filter chips
                  Row(
                    children: [
                      _buildFilterChip('All', 'all'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Income', 'income'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Expense', 'expense'),
                    ],
                  ),
                ],
              ),
            ),
            
            // Transactions list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredTransactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 100,
                                color: AppTheme.textGray,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No transactions found',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            await _loadTransactions();
                            widget.onUpdate?.call();
                          },
                          child: ListView.builder(
                            itemCount: _filteredTransactions.length,
                            itemBuilder: (context, index) {
                              final transaction = _filteredTransactions[index];
                              return TransactionCard(
                                transaction: transaction,
                                currency: _currency,
                                onDelete: () async {
                                  await DatabaseService.instance
                                      .deleteTransaction(transaction.id!);
                                  await _loadTransactions();
                                  widget.onUpdate?.call();
                                  
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Transaction deleted'),
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterType == value;
    Color chipColor;
    
    if (value == 'income') {
      chipColor = AppTheme.incomeGreen;
    } else if (value == 'expense') {
      chipColor = AppTheme.expenseRed;
    } else {
      chipColor = AppTheme.primaryPurple;
    }
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = value;
          _applyFilter();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected 
              ? chipColor 
              : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? chipColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textGray,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
