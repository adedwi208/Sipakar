import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static const _dbName = 'app.db';
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = join(await getDatabasesPath(), _dbName);

    // Copy dari assets cuma kalau file belum ada di perangkat
    if (!await File(dbPath).exists()) {
      await Directory(dirname(dbPath)).create(recursive: true);
      final data = await rootBundle.load('assets/database/$_dbName');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }

    return openDatabase(
      dbPath,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  // ---- query khusus users (tetap sama) ----

  Future<int> insertUser(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert('users', data, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  // ---- query khusus data master ----

  /// Semua program studi, urut nama (untuk tab Program Studi Data Master).
  Future<List<Map<String, dynamic>>> daftarProgramStudi() async {
    final db = await database;
    return db.query('program_studi', orderBy: 'nama_prodi ASC');
  }
}
