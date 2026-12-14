//lib/data/database/transaction_dao.dart
import 'package:sqflite/sqflite.dart';
import '../models/transaction_record.dart';
import 'database_helper.dart';

class TransactionDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> insertBatch(List<TransactionRecord> records) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    for (final record in records) {
      batch.insert(
        'transactions',
        record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<TransactionRecord>> getByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final datePrefix =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final maps = await db.query(
      'transactions',
      where: 'created_at LIKE ?',
      whereArgs: ['$datePrefix%'],
      orderBy: 'id DESC',
    );

    return maps.map((e) => TransactionRecord.fromMap(e)).toList();
  }

  /// Menghitung selisih kumulatif (total pemasukan - total pengeluaran) dari awal sampai akhir [date]
  Future<double> getCumulativeNetUpToDate(DateTime date) async {
    final db = await _dbHelper.database;
    final endOfDayPrefix =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}T23:59:59.999999';

    final maps = await db.query(
      'transactions',
      columns: ['type', 'amount'],
      where: 'created_at <= ?',
      whereArgs: [endOfDayPrefix],
    );

    double net = 0.0;
    for (final row in maps) {
      final amount = (row['amount'] as num).toDouble();
      if (row['type'] == 'income') {
        net += amount;
      } else {
        net -= amount;
      }
    }
    return net;
  }
  /// Mengambil daftar transaksi dalam rentang tanggal [start] s/d [end] (terbaru di atas)
  Future<List<TransactionRecord>> getByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _dbHelper.database;
    final startStr =
        '${start.year.toString().padLeft(4, '0')}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}T00:00:00.000000';
    final endStr =
        '${end.year.toString().padLeft(4, '0')}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}T23:59:59.999999';

    final maps = await db.query(
      'transactions',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [startStr, endStr],
      orderBy: 'created_at DESC, id DESC',
    );

    return maps.map((e) => TransactionRecord.fromMap(e)).toList();
  }
}