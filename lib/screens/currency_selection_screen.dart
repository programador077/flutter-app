import 'package:flutter/material.dart';
import '../models/currency.dart';
import '../services/preferences_service.dart';
import '../theme/app_theme.dart';

class CurrencySelectionScreen extends StatefulWidget {
  final Currency currentCurrency;

  const CurrencySelectionScreen({
    Key? key,
    required this.currentCurrency,
  }) : super(key: key);

  @override
  State<CurrencySelectionScreen> createState() =>
      _CurrencySelectionScreenState();
}

class _CurrencySelectionScreenState extends State<CurrencySelectionScreen> {
  late Currency _selectedCurrency;
  String _searchQuery = '';
  bool _showByRegion = true;

  @override
  void initState() {
    super.initState();
    _selectedCurrency = widget.currentCurrency;
  }

  List<Currency> get _filteredCurrencies {
    if (_searchQuery.isEmpty) {
      return Currencies.all;
    }
    
    return Currencies.all.where((currency) {
      return currency.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             currency.code.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _saveCurrency() async {
    await PreferencesService.instance.setSelectedCurrency(_selectedCurrency);
    if (mounted) {
      Navigator.pop(context, _selectedCurrency);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Currency changed to ${_selectedCurrency.name}'),
          backgroundColor: AppTheme.incomeGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Currency'),
        actions: [
          IconButton(
            icon: Icon(_showByRegion ? Icons.list : Icons.public),
            onPressed: () {
              setState(() {
                _showByRegion = !_showByRegion;
              });
            },
            tooltip: _showByRegion ? 'Show all' : 'Group by region',
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveCurrency,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search currency...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _showByRegion = false; // Switch to list view when searching
                });
              },
            ),
          ),
          
          // Currency list
          Expanded(
            child: _showByRegion && _searchQuery.isEmpty
                ? _buildRegionView()
                : _buildListView(),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionView() {
    return ListView.builder(
      itemCount: Currencies.byRegion.length,
      itemBuilder: (context, index) {
        final region = Currencies.byRegion.keys.elementAt(index);
        final currencies = Currencies.byRegion[region]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Icon(
                    _getRegionIcon(region),
                    color: AppTheme.primaryPurple,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    region,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.primaryPurple,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            ...currencies.map((currency) => _buildCurrencyTile(currency)),
            const Divider(height: 1),
          ],
        );
      },
    );
  }

  Widget _buildListView() {
    final currencies = _filteredCurrencies;
    
    if (currencies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: AppTheme.textGray,
            ),
            const SizedBox(height: 16),
            Text(
              'No currencies found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textGray,
                  ),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: currencies.length,
      itemBuilder: (context, index) {
        return _buildCurrencyTile(currencies[index]);
      },
    );
  }

  Widget _buildCurrencyTile(Currency currency) {
    final isSelected = currency == _selectedCurrency;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: isSelected ? AppTheme.primaryPurple.withOpacity(0.2) : null,
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryPurple.withOpacity(0.3)
                : AppTheme.cardLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              currency.symbol,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.primaryPurple : AppTheme.textWhite,
              ),
            ),
          ),
        ),
        title: Text(
          currency.name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(currency.code),
        trailing: isSelected
            ? const Icon(
                Icons.check_circle,
                color: AppTheme.primaryPurple,
              )
            : null,
        onTap: () {
          setState(() {
            _selectedCurrency = currency;
          });
        },
      ),
    );
  }

  IconData _getRegionIcon(String region) {
    switch (region) {
      case 'Americas':
        return Icons.public;
      case 'Europe':
        return Icons.euro;
      case 'Asia':
        return Icons.landscape;
      case 'Middle East':
        return Icons.mosque;
      case 'Oceania':
        return Icons.water;
      case 'Africa':
        return Icons.terrain;
      default:
        return Icons.location_on;
    }
  }
}
