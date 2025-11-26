import 'package:flutter/material.dart';
import '../models/transaction.dart' as model;
import '../models/currency.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_card.dart';
import '../theme/app_theme.dart';
import 'add_transaction_screen.dart';
import 'transactions_screen.dart';
import 'statistics_screen.dart';
import 'currency_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  double _balance = 0;
  double _monthlyIncome = 0;
  double _monthlyExpense = 0;
  List<model.Transaction> _recentTransactions = [];
  Currency _currency = Currencies.ars;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final db = DatabaseService.instance;
    final now = DateTime.now();
    
    final currency = await PreferencesService.instance.getSelectedCurrency();
    final balance = await db.getTotalBalance();
    final income = await db.getMonthlyIncome(now);
    final expense = await db.getMonthlyExpense(now);
    final transactions = await db.getAllTransactions();
    
    setState(() {
      _currency = currency;
      _balance = balance;
      _monthlyIncome = income;
      _monthlyExpense = expense;
      _recentTransactions = transactions.take(10).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );
          if (result == true) {
            _loadData();
          }
        },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 1) {
      return TransactionsScreen(onUpdate: _loadData);
    } else if (_selectedIndex == 2) {
      return const StatisticsScreen();
    } else if (_selectedIndex == 3) {
      return _buildSettings();
    }
    return _buildHome();
  }

  Widget _buildHome() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: BalanceCard(
                balance: _balance,
                monthlyIncome: _monthlyIncome,
                monthlyExpense: _monthlyExpense,
                currency: _currency,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Transactions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (_recentTransactions.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() => _selectedIndex = 1);
                      },
                      child: const Text('See All'),
                    ),
                ],
              ),
            ),
          ),
          if (_recentTransactions.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      size: 100,
                      color: AppTheme.textGray,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No transactions yet',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.textGray,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to add one',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final transaction = _recentTransactions[index];
                  return TransactionCard(
                    transaction: transaction,
                    currency: _currency,
                    onDelete: () async {
                      await DatabaseService.instance
                          .deleteTransaction(transaction.id!);
                      _loadData();
                    },
                  );
                },
                childCount: _recentTransactions.length,
              ),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Currency'),
                subtitle: Text('${_currency.name} (${_currency.symbol})'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CurrencySelectionScreen(
                        currentCurrency: _currency,
                      ),
                    ),
                  );
                  if (result != null) {
                    _loadData();
                  }
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About'),
                subtitle: const Text('Finance Tracker v1.0.0'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Finance Tracker',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(
                      Icons.account_balance_wallet,
                      size: 48,
                      color: AppTheme.primaryPurple,
                    ),
                    children: [
                      const Text(
                        'A modern personal finance tracking application built with Flutter.',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
