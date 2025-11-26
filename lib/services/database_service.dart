import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart';
import '../models/transaction.dart' as model;

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static sqflite.Database? _database;

  DatabaseService._init();

  Future<sqflite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance_tracker.db');
    return _database!;
  }

  Future<sqflite.Database> _initDB(String filePath) async {
    final dbPath = await sqflite.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sqflite.openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(sqflite.Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
    CREATE TABLE transactions (
      id $idType,
      title $textType,
      amount $realType,
      category $textType,
      type $textType,
      date $textType,
      note TEXT
    )
    ''');
  }

  // Create
  Future<model.Transaction> createTransaction(model.Transaction transaction) async {
    final db = await database;
    final id = await db.insert('transactions', transaction.toMap());
    return transaction.copyWith(id: id);
  }

  // Read all
  Future<List<model.Transaction>> getAllTransactions() async {
    final db = await database;
    final result = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    return result.map((json) => model.Transaction.fromMap(json)).toList();
  }

  // Read by ID
  Future<model.Transaction?> getTransaction(int id) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return model.Transaction.fromMap(maps.first);
    }
    return null;
  }

  // Get transactions by date range
  Future<List<model.Transaction>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return result.map((json) => model.Transaction.fromMap(json)).toList();
  }

  // Get transactions by type
  Future<List<model.Transaction>> getTransactionsByType(
    model.TransactionType type,
  ) async {
    final db = await database;
    final typeStr = type == model.TransactionType.income ? 'income' : 'expense';
    final result = await db.query(
      'transactions',
      where: 'type = ?',
      whereArgs: [typeStr],
      orderBy: 'date DESC',
    );
    return result.map((json) => model.Transaction.fromMap(json)).toList();
  }

  // Update
  Future<int> updateTransaction(model.Transaction transaction) async {
    final db = await database;
    return db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // Delete
  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get total balance
  Future<double> getTotalBalance() async {
    final transactions = await getAllTransactions();
    double balance = 0;
    for (var transaction in transactions) {
      if (transaction.type == model.TransactionType.income) {
        balance += transaction.amount;
      } else {
        balance -= transaction.amount;
      }
    }
    return balance;
  }

  // Get monthly income
  Future<double> getMonthlyIncome(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final transactions = await getTransactionsByDateRange(start, end);
    
    return transactions
        .where((t) => t.type == model.TransactionType.income)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  // Get monthly expense
  Future<double> getMonthlyExpense(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final transactions = await getTransactionsByDateRange(start, end);
    
    return transactions
        .where((t) => t.type == model.TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  // Get expenses by category for a month
  Future<Map<String, double>> getCategoryExpenses(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final transactions = await getTransactionsByDateRange(start, end);
    
    final Map<String, double> categoryTotals = {};
    
    for (var transaction in transactions) {
      if (transaction.type == model.TransactionType.expense) {
        categoryTotals[transaction.category] = 
            (categoryTotals[transaction.category] ?? 0) + transaction.amount;
      }
    }
    
    return categoryTotals;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
