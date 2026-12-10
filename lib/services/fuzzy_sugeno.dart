double _clamp(double nilai, double bawah, double atas) =>
    nilai < bawah ? bawah : (nilai > atas ? atas : nilai);

double _bulat2(double nilai) => (nilai * 100).round() / 100;

// Kode level Bab 7.1: -1 Rendah/Sedikit, 0 Sedang, +1 Tinggi/Banyak.
const List<int> _level = [-1, 0, 1];
const Map<int, String> _namaLevel = {-1: 'Rendah', 0: 'Sedang', 1: 'Tinggi'};

// --- Bab 6.2: fungsi keanggotaan -------------------------------------------
// Setiap fungsi mengembalikan map {level: derajat keanggotaan}.

/// Minat, semesta 1-5.
Map<int, double> muMinat(double x) => {
  -1: x <= 2 ? 1.0 : (x < 3 ? 3 - x : 0.0),
  0: (x <= 2 || x >= 4) ? 0.0 : (x < 3 ? x - 2 : 4 - x),
  1: x <= 3 ? 0.0 : (x < 4 ? x - 3 : 1.0),
};

/// Nilai raport, semesta 0-100. Peralihan 75-80 dan 80-85 disengaja.
Map<int, double> muNilai(double x) => {
  -1: x <= 70 ? 1.0 : (x < 80 ? (80 - x) / 10 : 0.0),
  0: (x <= 75 || x >= 85) ? 0.0 : (x < 80 ? (x - 75) / 5 : (85 - x) / 5),
  1: x <= 80 ? 0.0 : (x < 85 ? (x - 80) / 5 : 1.0),
};

/// Pendapatan orang tua, semesta 0-5 (juta rupiah/bulan).
Map<int, double> muPendapatan(double x) => {
  -1: x <= 1.5 ? 1.0 : (x < 2.5 ? 2.5 - x : 0.0),
  0: (x <= 1.5 || x >= 3.5) ? 0.0 : (x < 2.5 ? x - 1.5 : 3.5 - x),
  1: x <= 2.5 ? 0.0 : (x < 3.5 ? x - 2.5 : 1.0),
};

/// Jumlah tanggungan, semesta 1-7. Level -1 = Sedikit, +1 = Banyak.
Map<int, double> muTanggungan(double x) => {
  -1: x <= 1 ? 1.0 : (x < 4 ? (4 - x) / 3 : 0.0),
  0: (x <= 1 || x >= 7) ? 0.0 : (x < 4 ? (x - 1) / 3 : (7 - x) / 3),
  1: x <= 4 ? 0.0 : (x < 7 ? (x - 4) / 3 : 1.0),
};

// --- Bab 7.1: rubrik konstanta z -------------------------------------------

const Map<int, int> _kebutuhanPendapatan = {-1: 12, 0: 5, 1: -10};
const Map<int, int> _kebutuhanTanggungan = {-1: -5, 0: 5, 1: 12};

/// z (Kuliah, Bekerja, Kuliah Sambil Kerja) untuk satu aturan.
/// m, n, i, d adalah kode level -1/0/+1 untuk Minat, Nilai,
/// Pendapatan, dan Tanggungan.
List<double> konstantaZ(int m, int n, int i, int d) => [
  _clamp(50 + 18.0 * m + 12.0 * n + 10.0 * i - 8.0 * d, 5, 95),
  _clamp(50 - 20.0 * m - 10.0 * n - 8.0 * i + 8.0 * d, 5, 95),
  _clamp(
    40 +
        20.0 * m +
        10.0 * n +
        _kebutuhanPendapatan[i]! +
        _kebutuhanTanggungan[d]!,
    5,
    95,
  ),
];

// --- Hasil ------------------------------------------------------------------

class AturanAktif {
  final String minat;
  final String nilai;
  final String pendapatan;
  final String tanggungan;
  final double alpha;
  final List<double> z;

  const AturanAktif({
    required this.minat,
    required this.nilai,
    required this.pendapatan,
    required this.tanggungan,
    required this.alpha,
    required this.z,
  });
}

class HasilFuzzy {
  final double zKuliahMentah;
  final double zBekerjaMentah;
  final double zKskMentah;
  final double persenKuliah;
  final double persenBekerja;
  final double persenKsk;
  final String rekomendasiFuzzy;
  final List<AturanAktif> aturanAktif;

  const HasilFuzzy({
    required this.zKuliahMentah,
    required this.zBekerjaMentah,
    required this.zKskMentah,
    required this.persenKuliah,
    required this.persenBekerja,
    required this.persenKsk,
    required this.rekomendasiFuzzy,
    required this.aturanAktif,
  });

  /// Siap insert ke tabel hasil_fuzzy (tambah 'penilaian_id' sendiri).
  Map<String, Object?> toMap() => {
    'z_kuliah_mentah': zKuliahMentah,
    'z_bekerja_mentah': zBekerjaMentah,
    'z_ksk_mentah': zKskMentah,
    'persen_kuliah': persenKuliah,
    'persen_bekerja': persenBekerja,
    'persen_ksk': persenKsk,
    'rekomendasi_fuzzy': rekomendasiFuzzy,
  };
}

// --- Bab 7.3 + 8: inferensi, defuzzifikasi, normalisasi --------------------

/// Hitung persentase Kuliah / Bekerja / Kuliah Sambil Kerja.
///
/// Input mengikuti kolom input_penilaian: skorMinat 1-5,
/// nilaiRaport 0-100, pendapatanJuta 0-5, jumlahTanggungan 1-7.
/// Nilai di luar semesta dibatasi (clamp) ke batas semesta.
HasilFuzzy hitungFuzzy({
  required double skorMinat,
  required double nilaiRaport,
  required double pendapatanJuta,
  required double jumlahTanggungan,
}) {
  final minat = _clamp(skorMinat, 1, 5);
  final nilai = _clamp(nilaiRaport, 0, 100);
  final pendapatan = _clamp(pendapatanJuta, 0, 5);
  final tanggungan = _clamp(jumlahTanggungan, 1, 7);

  final mu = [
    muMinat(minat),
    muNilai(nilai),
    muPendapatan(pendapatan),
    muTanggungan(tanggungan),
  ];

  var totalAlpha = 0.0;
  final sigma = [0.0, 0.0, 0.0]; // Sigma(alpha * z) per output
  final aktif = <AturanAktif>[];

  for (final m in _level) {
    for (final n in _level) {
      for (final i in _level) {
        for (final d in _level) {
          var alpha = mu[0][m]!;
          for (final v in [mu[1][n]!, mu[2][i]!, mu[3][d]!]) {
            if (v < alpha) alpha = v;
          }
          if (alpha <= 0) continue;
          final z = konstantaZ(m, n, i, d);
          totalAlpha += alpha;
          for (var k = 0; k < 3; k++) {
            sigma[k] += alpha * z[k];
          }
          aktif.add(
            AturanAktif(
              minat: _namaLevel[m]!,
              nilai: _namaLevel[n]!,
              pendapatan: _namaLevel[i]!,
              tanggungan: const {-1: 'Sedikit', 0: 'Sedang', 1: 'Banyak'}[d]!,
              alpha: (alpha * 10000).round() / 10000,
              z: z,
            ),
          );
        }
      }
    }
  }

  if (totalAlpha == 0) {
    // Tidak seharusnya terjadi di dalam semesta.
    throw StateError('Tidak ada aturan aktif untuk input ini.');
  }

  final zMentah = sigma.map((s) => s / totalAlpha).toList();
  final totalZ = zMentah.fold<double>(0, (a, b) => a + b);
  final persen = zMentah.map((z) => _bulat2(z / totalZ * 100)).toList();

  const label = ['Kuliah', 'Bekerja', 'Kuliah Sambil Kerja'];
  final tertinggi = persen.reduce((a, b) => a > b ? a : b);
  final pemenang = [
    for (var k = 0; k < 3; k++)
      if (persen[k] == tertinggi) label[k],
  ];
  // Bab 9.4: persentase seri ditampilkan bersama untuk dibahas guru BK.
  final rekomendasi =
      pemenang.join(' / ') + (pemenang.length > 1 ? ' (seri)' : '');

  return HasilFuzzy(
    zKuliahMentah: _bulat2(zMentah[0]),
    zBekerjaMentah: _bulat2(zMentah[1]),
    zKskMentah: _bulat2(zMentah[2]),
    persenKuliah: persen[0],
    persenBekerja: persen[1],
    persenKsk: persen[2],
    rekomendasiFuzzy: rekomendasi,
    aturanAktif: aktif,
  );
}
