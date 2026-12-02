//lib/data/database/transaction_dao.dart
import 'package:sqflite/sqflite.dart';
import '../models/transaction_record.dart';
import 'database_helper.dart';

class TransactionDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Menyimpan 1 atau banyak transaksi sekaligus dalam 1 batch SQLite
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

  /// Mengambil daftar transaksi berdasarkan tanggal (YYYY-MM-DD), terbaru di atas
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
}