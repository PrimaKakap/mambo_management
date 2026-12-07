//lib/data/database/transaction_dao.dart
import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';

class BudgetDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<({double initialBalance, bool hasSetBalance})> getInitialBalance() async {
    final db = await _dbHelper.database;
    final rows = await db.query('app_settings', where: 'id = 1', limit: 1);

    if (rows.isEmpty) {
      return (initialBalance: 0.0, hasSetBalance: false);
    }

    final row = rows.first;
    return (
      initialBalance: (row['initial_balance'] as num?)?.toDouble() ?? 0.0,
      hasSetBalance: (row['has_set_balance'] as int? ?? 0) == 1,
    );
  }

  Future<void> saveInitialBalance(double amount) async {
    final db = await _dbHelper.database;
    await db.insert(
      'app_settings',
      {
        'id': 1,
        'initial_balance': amount,
        'has_set_balance': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}