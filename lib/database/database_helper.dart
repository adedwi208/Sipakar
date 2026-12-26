import 'package:sqflite/sqflite.dart';

import 'database_path_stub.dart'
    if (dart.library.io) 'database_path_io.dart'
    if (dart.library.js_interop) 'database_path_web.dart';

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
    final dbPath = await prepareDatabasePath(_dbName);

    return openDatabase(
      dbPath,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onOpen: (db) async {
        await db.execute('DROP TABLE IF EXISTS kampus_program_studi');
        await db.execute('DROP TABLE IF EXISTS program_studi');
        final kolom = await db.rawQuery(
          'PRAGMA table_info(input_penilaian)',
        );
        final adaJurusanDiminati = kolom.any(
          (baris) => baris['name'] == 'jurusan_diminati',
        );
        if (adaJurusanDiminati) {
          await db.execute(
            'ALTER TABLE input_penilaian DROP COLUMN jurusan_diminati',
          );
        }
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

}
