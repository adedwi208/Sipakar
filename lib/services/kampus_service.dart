import '../database/database_helper.dart';
import '../models/kampus_model.dart';

/// Akses data master kampus dari SQLite lokal.
/// Halaman cukup memanggil service ini, tidak query database langsung.
class KampusService {
  final DatabaseHelper _helper;

  KampusService([DatabaseHelper? helper])
      : _helper = helper ?? DatabaseHelper.instance;

  /// Semua kampus, urut kota lalu biaya termurah.
  Future<List<Kampus>> semuaKampus() async {
    final db = await _helper.database;
    final rows = await db.query(
      'kampus',
      orderBy: 'kota ASC, estimasi_biaya_semester ASC',
    );
    return rows.map(Kampus.fromMap).toList();
  }

  /// Daftar kota yang tersedia, untuk dropdown filter.
  Future<List<String>> daftarKota() async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT kota FROM kampus WHERE kota IS NOT NULL ORDER BY kota ASC',
    );
    return rows.map((r) => r['kota'] as String).toList();
  }

  /// Filter kampus untuk halaman rekomendasi.
  ///
  /// [kota] null = semua kota.
  /// [kemampuanBiaya] null = tanpa batas biaya; kampus yang biayanya
  /// di atas kemampuan tidak ikut tampil.
  /// [jadwal] 'reguler' atau 'fleksibel'; kampus berjadwal 'keduanya'
  /// selalu cocok. Null = semua jadwal.
  /// [kataKunci] pencarian nama kampus.
  Future<List<Kampus>> filterKampus({
    String? kota,
    int? kemampuanBiaya,
    String? jadwal,
    String? kataKunci,
  }) async {
    final db = await _helper.database;
    final where = <String>[];
    final args = <Object?>[];

    if (kota != null && kota.isNotEmpty) {
      where.add('kota = ?');
      args.add(kota);
    }
    if (kemampuanBiaya != null) {
      where.add('estimasi_biaya_semester <= ?');
      args.add(kemampuanBiaya);
    }
    if (jadwal != null && jadwal.isNotEmpty) {
      where.add("(jadwal = ? OR jadwal = 'keduanya')");
      args.add(jadwal);
    }
    if (kataKunci != null && kataKunci.trim().isNotEmpty) {
      where.add('nama_kampus LIKE ?');
      args.add('%${kataKunci.trim()}%');
    }

    final rows = await db.query(
      'kampus',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: where.isEmpty ? null : args,
      orderBy: 'estimasi_biaya_semester ASC',
    );
    return rows.map(Kampus.fromMap).toList();
  }

}
