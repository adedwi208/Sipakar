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

  // ---- program studi (rekomendasi prodi) ----

  /// Nama prodi yang dibuka satu kampus, urut nama.
  /// Kosong kalau kampus itu belum ada data prodinya di DB.
  Future<List<String>> prodiDiKampus(int kampusId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      '''
      SELECT p.nama_prodi
      FROM kampus_program_studi kp
      JOIN program_studi p ON p.id = kp.prodi_id
      WHERE kp.kampus_id = ?
      ORDER BY p.nama_prodi ASC
      ''',
      [kampusId],
    );
    return rows.map((r) => r['nama_prodi'] as String).toList();
  }

  /// Semua pemetaan prodi, dikelompokkan per kampus_id, dalam satu query.
  /// Dipakai halaman Kampus supaya tidak query per kartu.
  Future<Map<int, List<String>>> prodiSemuaKampus() async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      '''
      SELECT kp.kampus_id, p.nama_prodi
      FROM kampus_program_studi kp
      JOIN program_studi p ON p.id = kp.prodi_id
      ORDER BY p.nama_prodi ASC
      ''',
    );
    final hasil = <int, List<String>>{};
    for (final r in rows) {
      hasil
          .putIfAbsent(r['kampus_id'] as int, () => [])
          .add(r['nama_prodi'] as String);
    }
    return hasil;
  }

  /// Semua nama prodi di DB, urut nama — sumber dropdown Jurusan
  /// Diminati di form Input, supaya user hanya memilih prodi yang
  /// memang ada datanya (dan cocok dengan pencocokan FC05).
  Future<List<String>> daftarProgramStudi() async {
    final db = await _helper.database;
    final rows = await db.query(
      'program_studi',
      columns: ['nama_prodi'],
      orderBy: 'nama_prodi ASC',
    );
    return rows.map((r) => r['nama_prodi'] as String).toList();
  }
}
