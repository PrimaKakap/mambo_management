// lib/data/database/database_helper.dart
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mambo_manajemen.db');

    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_id TEXT NOT NULL,
            type TEXT NOT NULL,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await _createSettingsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createSettingsTable(db);
        }
        if (oldVersion < 3) {
          await _upgradeSettingsToV3(db);
        }
      },
    );
  }

  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        initial_balance REAL NOT NULL DEFAULT 0,
        has_set_balance INTEGER NOT NULL DEFAULT 0,
        sfx_volume REAL NOT NULL DEFAULT 0.8,
        bgm_volume REAL NOT NULL DEFAULT 0.45,
        use_custom_bgm INTEGER NOT NULL DEFAULT 0,
        custom_bgm_path TEXT,
        custom_bgm_name TEXT,
        is_dark_mode INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.insert(
      'app_settings',
      {
        'id': 1,
        'initial_balance': 0.0,
        'has_set_balance': 0,
        'sfx_volume': 0.8,
        'bgm_volume': 0.45,
        'use_custom_bgm': 0,
        'custom_bgm_path': null,
        'custom_bgm_name': null,
        'is_dark_mode': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> _upgradeSettingsToV3(Database db) async {
    const columns = [
      'ALTER TABLE app_settings ADD COLUMN sfx_volume REAL NOT NULL DEFAULT 0.8',
      'ALTER TABLE app_settings ADD COLUMN bgm_volume REAL NOT NULL DEFAULT 0.45',
      'ALTER TABLE app_settings ADD COLUMN use_custom_bgm INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE app_settings ADD COLUMN custom_bgm_path TEXT',
      'ALTER TABLE app_settings ADD COLUMN custom_bgm_name TEXT',
      'ALTER TABLE app_settings ADD COLUMN is_dark_mode INTEGER NOT NULL DEFAULT 0',
    ];
    for (final sql in columns) {
      try {
        await db.execute(sql);
      } catch (_) {
        // Abaikan jika kolom sudah ada
      }
    }
  }

  Future getAppSettings() async {
    final db = await database;
    final rows = await db.query('app_settings', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      await _createSettingsTable(db);
      final fresh = await db.query('app_settings', where: 'id = 1', limit: 1);
      return fresh.isNotEmpty ? Map<String, dynamic>.from(fresh.first) : {};
    }
    return Map<String, dynamic>.from(rows.first);
  }

  Future<void> updateAppSettings(Map<String, dynamic> values) async {
    final db = await database;
    await getAppSettings(); // Pastikan baris id = 1 tersedia
    await db.update(
      'app_settings',
      values,
      where: 'id = 1',
    );
  }

  /// Menghapus seluruh data pencatatan & mengembalikan pengaturan ke setelan default
  Future<void> resetAllData() async {
    final currentSettings = await getAppSettings();
    final oldCustomPath = currentSettings['custom_bgm_path'] as String?;

    if (oldCustomPath != null && oldCustomPath.isNotEmpty) {
      try {
        final oldFile = File(oldCustomPath);
        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      } catch (_) {}
    }

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.insert(
        'app_settings',
        {
          'id': 1,
          'initial_balance': 0.0,
          'has_set_balance': 0,
          'sfx_volume': 0.8,
          'bgm_volume': 0.45,
          'use_custom_bgm': 0,
          'custom_bgm_path': null,
          'custom_bgm_name': null,
          'is_dark_mode': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }
}