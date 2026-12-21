import '../database/database_helper.dart';

/// Satu baris riwayat penilaian milik satu user, siap tampil di layar
/// Riwayat Analisis.
class RiwayatPenilaian {
  final int penilaianId;
  final String tanggal;
  final String nama;
  final double persenKuliah;
  final double persenBekerja;
  final double persenKsk;
  final String rekomendasiFuzzy;
  final String status;

  const RiwayatPenilaian({
    required this.penilaianId,
    required this.tanggal,
    required this.nama,
    required this.persenKuliah,
    required this.persenBekerja,
    required this.persenKsk,
    required this.rekomendasiFuzzy,
    required this.status,
  });

  double get persenUtama {
    if (rekomendasiFuzzy.contains('Kuliah Sambil Kerja')) return persenKsk;
    if (rekomendasiFuzzy.startsWith('Kuliah')) return persenKuliah;
    if (rekomendasiFuzzy.contains('Bekerja')) return persenBekerja;
    var tertinggi = persenKuliah;
    if (persenBekerja > tertinggi) tertinggi = persenBekerja;
    if (persenKsk > tertinggi) tertinggi = persenKsk;
    return tertinggi;
  }

  static String formatPersen(double nilai) =>
      '${nilai.toStringAsFixed(2).replaceAll('.', ',')}%';
}

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// '2026-12-09 15:18:47' -> '9 Desember 2026'.
String _formatTanggal(String tanggalDb) {
  final tanggal = DateTime.tryParse(tanggalDb);
  if (tanggal == null) return tanggalDb;
  return '${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';
}

/// Akses riwayat penilaian dari SQLite lokal.
/// Layar cukup memanggil service ini, tidak query database langsung.
class RiwayatService {
  final DatabaseHelper _helper;

  RiwayatService([DatabaseHelper? helper])
      : _helper = helper ?? DatabaseHelper.instance;

  /// Semua penilaian milik [usersId], terbaru dulu.
  /// Status diambil dari tabel rekomendasi (satu baris per hasil).
  Future<List<RiwayatPenilaian>> riwayat(int usersId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      '''
      SELECT ip.id AS penilaian_id, ip.tanggal, u.nama,
             hf.persen_kuliah, hf.persen_bekerja, hf.persen_ksk,
             hf.rekomendasi_fuzzy,
             (SELECT r.status FROM rekomendasi r
               WHERE r.hasil_id = hf.id LIMIT 1) AS status
      FROM input_penilaian ip
      JOIN hasil_fuzzy hf ON hf.penilaian_id = ip.id
      JOIN users u ON u.id = ip.users_id
      WHERE ip.users_id = ?
      ORDER BY ip.tanggal DESC, ip.id DESC
      ''',
      [usersId],
    );
    return rows.map((row) {
      return RiwayatPenilaian(
        penilaianId: row['penilaian_id'] as int,
        tanggal: _formatTanggal(row['tanggal'] as String),
        nama: row['nama'] as String,
        persenKuliah: (row['persen_kuliah'] as num).toDouble(),
        persenBekerja: (row['persen_bekerja'] as num).toDouble(),
        persenKsk: (row['persen_ksk'] as num).toDouble(),
        rekomendasiFuzzy: row['rekomendasi_fuzzy'] as String,
        status: (row['status'] as String?) ?? 'direkomendasikan',
      );
    }).toList();
  }

  /// Jumlah penilaian milik [usersId], untuk kartu riwayat di dashboard.
  Future<int> jumlahRiwayat(int usersId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM input_penilaian WHERE users_id = ?',
      [usersId],
    );
    return (rows.first['jumlah'] as int?) ?? 0;
  }
}
