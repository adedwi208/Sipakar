import '../database/database_helper.dart';
import '../models/beasiswa_model.dart';

/// Akses data master beasiswa dari SQLite lokal.
class BeasiswaService {
  final DatabaseHelper _helper;

  BeasiswaService([DatabaseHelper? helper])
      : _helper = helper ?? DatabaseHelper.instance;

  /// Semua beasiswa, urut nama.
  Future<List<Beasiswa>> semuaBeasiswa() async {
    final db = await _helper.database;
    final rows = await db.query('beasiswa', orderBy: 'nama_beasiswa ASC');
    return rows.map(Beasiswa.fromMap).toList();
  }

  /// Beasiswa yang tersedia di satu kampus, lewat tabel penghubung
  /// kampus_beasiswa.
  Future<List<Beasiswa>> beasiswaDiKampus(int kampusId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      '''
      SELECT b.*
      FROM beasiswa b
      JOIN kampus_beasiswa kb ON kb.beasiswa_id = b.id
      WHERE kb.kampus_id = ?
      ORDER BY b.nama_beasiswa ASC
      ''',
      [kampusId],
    );
    return rows.map(Beasiswa.fromMap).toList();
  }
}
