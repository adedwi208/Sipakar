import '../database/database_helper.dart';
import 'forward_chaining.dart';
import 'fuzzy_sugeno.dart';

/// Hasil satu kali proses penilaian, siap ditampilkan frontend.
class HasilPenilaian {
  final int penilaianId;
  final int hasilFuzzyId;
  final double skorMinat;
  final HasilFuzzy hasilFuzzy;
  final HasilFc hasilFc;

  const HasilPenilaian({
    required this.penilaianId,
    required this.hasilFuzzyId,
    required this.skorMinat,
    required this.hasilFuzzy,
    required this.hasilFc,
  });
}

/// Pipeline penilaian end-to-end (bagian backend):
/// jawaban kuesioner + data siswa -> input_penilaian -> Fuzzy Sugeno
/// -> hasil_fuzzy -> Forward Chaining atas data master kampus/beasiswa
/// -> rekomendasi. Semua insert dalam satu transaksi: kalau satu langkah
/// gagal, semuanya dibatalkan (rollback), tidak ada data setengah jadi.
class PenilaianService {
  final DatabaseHelper _helper;

  PenilaianService([DatabaseHelper? helper])
    : _helper = helper ?? DatabaseHelper.instance;

  /// [jawaban] skor Likert 1-5 per pertanyaan_id, idealnya 15 pernyataan.
  /// [pendapatanAsli] rupiah/bulan, [jumlahTanggungan] orang.
  Future<HasilPenilaian> prosesPenilaian({
    required int usersId,
    required Map<int, int> jawaban,
    required double nilaiRaport,
    required int pendapatanAsli,
    required int jumlahTanggungan,
    String? jurusanDiminati,
    String? domisili,
    double? jarakMaksKm,
    int? kemampuanBiaya,
    String? pilihanJadwal, // 'reguler' / 'fleksibel'
    bool bersediaKsk = false,
  }) async {
    if (jawaban.isEmpty) {
      throw ArgumentError('Jawaban kuesioner tidak boleh kosong');
    }
    final skorMinat = jawaban.values.reduce((a, b) => a + b) / jawaban.length;
    final pendapatanFuzzy = (pendapatanAsli / 1000000).clamp(0, 5).toDouble();
    final tanggunganFuzzy = jumlahTanggungan.clamp(1, 7).toDouble();

    final hasilFuzzy = hitungFuzzy(
      skorMinat: skorMinat,
      nilaiRaport: nilaiRaport,
      pendapatanJuta: pendapatanFuzzy,
      jumlahTanggungan: tanggunganFuzzy,
    );

    final db = await _helper.database;
    late HasilPenilaian hasil;

    await db.transaction((txn) async {
      final penilaianId = await txn.insert('input_penilaian', {
        'users_id': usersId,
        'skor_minat': skorMinat,
        'nilai_raport': nilaiRaport,
        'pendapatan_asli': pendapatanAsli,
        'pendapatan_fuzzy': pendapatanFuzzy,
        'jumlah_tanggungan_asli': jumlahTanggungan,
        'tanggungan_fuzzy': tanggunganFuzzy,
        'jurusan_diminati': jurusanDiminati,
        'domisili': domisili,
        'jarak_maks_km': jarakMaksKm,
        'kemampuan_biaya': kemampuanBiaya,
        'pilihan_jadwal': pilihanJadwal,
        'bersedia_ksk': bersediaKsk ? 1 : 0,
      });

      for (final entry in jawaban.entries) {
        await txn.insert('jawaban_minat', {
          'users_id': usersId,
          'pertanyaan_id': entry.key,
          'penilaian_id': penilaianId,
          'skor': entry.value,
        });
      }

      final hasilFuzzyId = await txn.insert('hasil_fuzzy', {
        'penilaian_id': penilaianId,
        ...hasilFuzzy.toMap(),
      });

      final daftarKampus = await _muatKampus(txn);
      final hasilFc = jalankanFc(
        FaktaSiswa(
          skorMinat: skorMinat,
          nilaiRaport: nilaiRaport,
          pendapatanFuzzy: pendapatanFuzzy,
          tanggunganFuzzy: tanggunganFuzzy,
          jurusanDiminati: jurusanDiminati,
          jarakMaksKm: jarakMaksKm,
          kemampuanBiaya: kemampuanBiaya,
          pilihanJadwal: pilihanJadwal,
        ),
        hasilFuzzy,
        daftarKampus,
      );

      // Simpan maksimal 5 kandidat teratas supaya tabel rekomendasi
      // tidak dibanjiri seluruh kampus yang lolos filter.
      final teratas = HasilFc(
        aturanMenyala: hasilFc.aturanMenyala,
        perluDiperiksa: hasilFc.perluDiperiksa,
        kesimpulan: hasilFc.kesimpulan,
        kandidat: hasilFc.kandidat.take(5).toList(),
        status: hasilFc.status,
      );
      for (final baris in barisRekomendasi(hasilFuzzyId, teratas)) {
        await txn.insert('rekomendasi', baris);
      }

      hasil = HasilPenilaian(
        penilaianId: penilaianId,
        hasilFuzzyId: hasilFuzzyId,
        skorMinat: skorMinat,
        hasilFuzzy: hasilFuzzy,
        hasilFc: teratas,
      );
    });

    return hasil;
  }

  /// Muat kampus + prodi + beasiswanya dari tabel penghubung.
  Future<List<KampusInput>> _muatKampus(dynamic txn) async {
    final kampusRows = await txn.query('kampus');
    final prodiRows = await txn.rawQuery('''
      SELECT kp.kampus_id, p.nama_prodi
      FROM kampus_program_studi kp
      JOIN program_studi p ON p.id = kp.prodi_id
    ''');
    final beasiswaRows = await txn.rawQuery('''
      SELECT kb.kampus_id, b.id, b.nama_beasiswa, b.jenis
      FROM kampus_beasiswa kb
      JOIN beasiswa b ON b.id = kb.beasiswa_id
    ''');

    final prodiPerKampus = <int, List<String>>{};
    for (final r in prodiRows) {
      prodiPerKampus
          .putIfAbsent(r['kampus_id'] as int, () => [])
          .add(r['nama_prodi'] as String);
    }
    final beasiswaPerKampus = <int, List<BeasiswaInput>>{};
    for (final r in beasiswaRows) {
      beasiswaPerKampus
          .putIfAbsent(r['kampus_id'] as int, () => [])
          .add(
            BeasiswaInput(
              id: r['id'] as int,
              namaBeasiswa: r['nama_beasiswa'] as String,
              jenis: r['jenis'] as String?,
            ),
          );
    }

    return kampusRows
        .map(
          (r) => KampusInput(
            id: r['id'] as int,
            namaKampus: r['nama_kampus'] as String,
            akreditasi: r['akreditasi'] as String?,
            estimasiBiayaSemester: r['estimasi_biaya_semester'] as int?,
            jadwal: r['jadwal'] as String?,
            programStudi: prodiPerKampus[r['id'] as int] ?? const [],
            beasiswa: beasiswaPerKampus[r['id'] as int] ?? const [],
          ),
        )
        .toList();
  }
}
