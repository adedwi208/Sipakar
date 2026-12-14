import 'package:flutter/material.dart';
import '../models/student_input.dart';
import '../services/forward_chaining.dart';
import '../services/fuzzy_sugeno.dart';
import '../services/kampus_service.dart';
import '../services/penilaian_service.dart';
import '../widgets/centered_content.dart';
import '../widgets/page_transition.dart';
import 'dashboard_screen.dart';

// Data contoh untuk tampilan, dipakai saat membuka Hasil Analisis dari dashboard.
// Persentase di bawah ini contoh statis dari Bab 8 dokumen rancangan:
// minat 4,2; nilai 82; pendapatan Rp2.000.000; tanggungan 5.
// Nilai ini sama persis dengan yang dihasilkan pipeline backend
// (PenilaianService) untuk input contoh tersebut — sudah diverifikasi
// ulang dari rumus fuzzy_sugeno.dart + forward_chaining.dart:
// 8 aturan aktif, Σα 3,133, Z mentah 65,21 / 32,72 / 81,16.
// FC untuk input contoh: hanya FC03 yang menyala; tidak ada kampus
// kandidat (delapan kampus yang punya prodi Sistem Informasi — UI, UB,
// BINUS, Telkom, Gunadarma, Mercu Buana, UBSI, UNIKOM — biayanya
// semua di atas kemampuan biaya contoh Rp3.000.000), sehingga
// statusnya 'perlu pendampingan guru BK'.
const _contohBab8 = HasilPenilaian(
  penilaianId: 0,
  hasilFuzzyId: 0,
  skorMinat: 4.2,
  hasilFuzzy: HasilFuzzy(
    zKuliahMentah: 65.21,
    zBekerjaMentah: 32.72,
    zKskMentah: 81.16,
    persenKuliah: 36.41,
    persenBekerja: 18.27,
    persenKsk: 45.32,
    rekomendasiFuzzy: 'Kuliah Sambil Kerja',
    aturanAktif: [],
  ),
  hasilFc: HasilFc(
    aturanMenyala: ['FC03'],
    perluDiperiksa: ['FC01', 'FC02'],
    kesimpulan: [
      'FC03: Prioritaskan kampus dekat dan/atau fleksibel serta bantuan biaya pendidikan.',
    ],
    kandidat: [],
    status: 'perlu pendampingan guru BK',
  ),
);

// Data contoh untuk tampilan, dipakai saat membuka Hasil Analisis dari dashboard.
// Input contoh Bab 8: minat 4,2; nilai 82; pendapatan Rp2.000.000;
// tanggungan 5; jurusan Sistem Informasi; kemampuan biaya Rp3.000.000.
const sampleStudentInput = StudentInput(
  nama: 'Andi Pratama',
  jawabanMinat: [4, 4, 4, 5, 4, 4, 4, 5, 4, 5, 4, 4, 4, 4, 4],
  nilaiRaport: 82,
  pendapatanGabungan: 2000000,
  jumlahTanggungan: 5,
  jurusanDiminati: 'Sistem Informasi',
  kemampuanBiaya: 3000000,
  pilihanJadwal: 'fleksibel',
  bersediaKsk: true,
);

class _HasilBaris {
  final String label;
  final IconData icon;
  final double persen;
  final Color warna;

  const _HasilBaris({
    required this.label,
    required this.icon,
    required this.persen,
    required this.warna,
  });
}

class ResultScreen extends StatelessWidget {
  final StudentInput input;

  // Hasil penilaian dari PenilaianService backend (fuzzy + FC).
  // Null kalau dibuka dari dashboard tanpa isi form: dipakai contoh Bab 8.
  final HasilPenilaian? hasil;

  const ResultScreen({super.key, required this.input, this.hasil});

  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color darkNavy = const Color(0xFF1B2A52);
  final Color badgeColor = const Color(0xFFEAF1FF);

  // Warna bar per hasil (sesuai mockup): KSK biru, Kuliah oranye,
  // Bekerja hijau.
  final Color kskColor = const Color(0xFF3157C8);
  final Color kuliahColor = const Color(0xFFF59E0B);
  final Color bekerjaColor = const Color(0xFF059669);

  // Persen dan rekomendasi berasal dari HasilPenilaian backend
  // (PenilaianService: Fuzzy Sugeno 81 aturan + Forward Chaining
  // FC01-FC06), bukan contoh statis lagi — kecuali saat dibuka dari
  // dashboard tanpa isi form, yang memakai contoh Bab 8 di atas.
  // Untuk input contoh Bab 8 — minat 4,2; nilai 82; pendapatan
  // Rp2.000.000; tanggungan 5 — hasilnya tetap Kuliah 36,41% /
  // Bekerja 18,27% / KSK 45,32% → Kuliah Sambil Kerja.
  // Perhitungan (fuzzifikasi, aturan aktif, α, z) TIDAK ditampilkan di
  // layar ini, sesuai permintaan KING: hanya hasil akhirnya saja.
  String _formatPersen(double value) {
    return '${value.toStringAsFixed(2).replaceAll('.', ',')}%';
  }

  // Rekomendasi utama untuk kartu besar: label persen tertinggi.
  // Seri (rekomendasiFuzzy diakhiri '(seri)') ditampilkan gabungan.
  String _rekomendasiUtama(HasilFuzzy fuzzy) {
    final persen = {
      'Kuliah': fuzzy.persenKuliah,
      'Bekerja': fuzzy.persenBekerja,
      'Kuliah Sambil Kerja': fuzzy.persenKsk,
    };
    final terurut = persen.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (fuzzy.rekomendasiFuzzy.contains('(seri)')) {
      return '${terurut[0].key} / ${terurut[1].key} (Seri)';
    }
    return terurut[0].key;
  }

  double _persenTertinggi(HasilFuzzy fuzzy) {
    var tertinggi = fuzzy.persenKuliah;
    if (fuzzy.persenBekerja > tertinggi) tertinggi = fuzzy.persenBekerja;
    if (fuzzy.persenKsk > tertinggi) tertinggi = fuzzy.persenKsk;
    return tertinggi;
  }

  bool _isSeri(HasilFuzzy fuzzy) =>
      fuzzy.rekomendasiFuzzy.contains('(seri)');

  bool _perluPendampingan(HasilFc fc) =>
      fc.status == 'perlu pendampingan guru BK';

  String _formatRupiah(double value) {
    final angka = value.round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < angka.length; i++) {
      if (i > 0 && (angka.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(angka[i]);
    }
    return 'Rp $buffer';
  }

  String _taglineUtama(String rekomendasi, bool isSeri, bool perluPendampingan) {
    if (isSeri) {
      return 'Dua pilihan teratas punya skor yang sama — bahas bersama guru BK ya.';
    }
    if (perluPendampingan) {
      return 'Hasilnya perlu dibahas bersama guru BK untuk keputusan terbaik.';
    }
    if (rekomendasi == 'Kuliah') {
      return 'Lanjutkan pendidikan ke perguruan tinggi untuk masa depan yang lebih baik!';
    }
    if (rekomendasi == 'Bekerja') {
      return 'Mulai bekerja dan bangun kariermu dari sekarang!';
    }
    return 'Gabungkan pendidikan dan karier untuk masa depan yang lebih baik!';
  }

  // Alasan rekomendasi: dua alasan dasar dari input + kesimpulan
  // Forward Chaining (FC01/FC02/FC03) + catatan status dari backend.
  List<String> _alasanRekomendasi(StudentInput input, HasilPenilaian hasil) {
    final fc = hasil.hasilFc;
    final alasan = <String>[
      'Minatmu melanjutkan pendidikan tinggi (rata-rata ${input.skorMinat.toStringAsFixed(1).replaceAll('.', ',')} dari skala 5).',
      'Nilai raportmu ${input.nilaiRaport.toStringAsFixed(0)} dari 100.',
      ...fc.kesimpulan,
    ];
    if (fc.status == 'perlu pendampingan guru BK') {
      alasan.add(
        'Belum ada kampus yang lolos saringan, jadi hasilnya perlu dibahas bersama guru BK.',
      );
    }
    if (fc.status == 'seri - dibahas dengan guru BK') {
      alasan.add(
        'Dua pilihan teratas punya persentase yang sama, jadi hasilnya perlu dibahas bersama guru BK.',
      );
    }
    if (fc.status == 'kandidat perlu verifikasi data kampus') {
      alasan.add(
        'Kampus kandidat masih perlu verifikasi data (program studi atau biaya).',
      );
    }
    return alasan;
  }

  // Tiga hasil urut dari persen terbesar, untuk Ringkasan Hasil dan
  // Nilai Alternatif.
  List<_HasilBaris> _hasilTerurut(HasilFuzzy hasil) {
    final baris = <_HasilBaris>[
      _HasilBaris(
        label: 'Kuliah Sambil Kerja',
        icon: Icons.school_outlined,
        persen: hasil.persenKsk,
        warna: kskColor,
      ),
      _HasilBaris(
        label: 'Kuliah',
        icon: Icons.menu_book_outlined,
        persen: hasil.persenKuliah,
        warna: kuliahColor,
      ),
      _HasilBaris(
        label: 'Bekerja',
        icon: Icons.work_outline,
        persen: hasil.persenBekerja,
        warna: bekerjaColor,
      ),
    ];
    baris.sort((a, b) => b.persen.compareTo(a.persen));
    return baris;
  }

  // Header biru gradasi dengan sudut bawah membulat, tombol kembali,
  // judul, dan tombol beranda (sesuai mockup).
  Widget _header(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2F6BFF), Color(0xFF3157C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          // Lingkaran dekoratif kanan atas.
          Positioned(
            top: -70,
            right: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            top: true,
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Hasil Analisis',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.home, color: Colors.white),
                    tooltip: 'Beranda',
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        slideRoute(const DashboardScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu putih (sesuai mockup).
  Widget _kartu({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  // Judul seksi di dalam kartu: ikon + teks.
  Widget _judulSeksi(IconData icon, String title, {Color? warnaIkon}) {
    return Row(
      children: [
        Icon(icon, color: warnaIkon ?? primaryColor, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkNavy,
          ),
        ),
      ],
    );
  }

  // Pil "Skor" di kartu rekomendasi utama: bintang + "Skor" + persen.
  Widget _skorPill(String persenTeks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 16),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Skor',
                style: TextStyle(fontSize: 10, color: Colors.white),
              ),
              Text(
                persenTeks,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Kartu rekomendasi utama: gradasi biru.
  // Baris atas: label + pil Skor (lebar penuh, jadi label tidak terpotong).
  // Baris bawah: ilustrasi besar + garis + nama + tagline.
  Widget _kartuRekomendasiUtama(
    String rekomendasiUtama,
    String persenTeks,
    String tagline,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3157C8), Color(0xFF2748A5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Rekomendasi Utama',
                style: TextStyle(fontSize: 13, color: Colors.white),
              ),
              const Spacer(),
              _skorPill(persenTeks),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 110,
                height: 96,
                child: Image.asset(
                  'assets/images/achievement.png',
                  fit: BoxFit.contain,
                ),
              ),
              Container(
                width: 1,
                height: 96,
                color: Colors.white.withValues(alpha: 0.30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rekomendasiUtama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tagline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.90),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Satu baris hasil: ikon + nama + bar + persen.
  // lingkaranIkon true = ikon di dalam lingkaran biru muda (Ringkasan Hasil),
  // false = ikon polos (Nilai Alternatif).
  Widget _hasilRow({
    required String label,
    required IconData icon,
    required double persen,
    required String persenTeks,
    required Color warna,
    bool lingkaranIkon = true,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lingkaranIkon)
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primaryColor, size: 22),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Icon(icon, color: primaryColor, size: 24),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: persen / 100),
                duration: const Duration(milliseconds: 900),
                builder: (context, value, child) {
                  return Container(
                    height: 8,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7F5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: Container(
                        decoration: BoxDecoration(
                          color: warna,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          persenTeks,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: darkNavy,
          ),
        ),
      ],
    );
  }

  // Kartu Ringkasan Hasil: 3 hasil urut dari persen terbesar.
  Widget _kartuRingkasanHasil(List<_HasilBaris> terurut) {
    return _kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulSeksi(Icons.bar_chart_outlined, 'Ringkasan Hasil'),
          const SizedBox(height: 16),
          _hasilRow(
            label: terurut[0].label,
            icon: terurut[0].icon,
            persen: terurut[0].persen,
            persenTeks: _formatPersen(terurut[0].persen),
            warna: terurut[0].warna,
          ),
          const SizedBox(height: 16),
          _hasilRow(
            label: terurut[1].label,
            icon: terurut[1].icon,
            persen: terurut[1].persen,
            persenTeks: _formatPersen(terurut[1].persen),
            warna: terurut[1].warna,
          ),
          const SizedBox(height: 16),
          _hasilRow(
            label: terurut[2].label,
            icon: terurut[2].icon,
            persen: terurut[2].persen,
            persenTeks: _formatPersen(terurut[2].persen),
            warna: terurut[2].warna,
          ),
        ],
      ),
    );
  }

  // Kartu Insight Penting: alasan dengan centang hijau.
  Widget _kartuInsight(List<String> alasan) {
    return _kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulSeksi(Icons.lightbulb_outline, 'Insight Penting'),
          const SizedBox(height: 14),
          ...alasan.map(
            (alasan) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 22,
                    color: Color(0xFF059669),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alasan,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: darkNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu Nilai Alternatif: 3 hasil yang sama, ikon polos.
  Widget _kartuNilaiAlternatif(List<_HasilBaris> terurut) {
    return _kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulSeksi(
            Icons.emoji_events_outlined,
            'Nilai Alternatif',
            warnaIkon: Colors.amber,
          ),
          const SizedBox(height: 16),
          _hasilRow(
            label: terurut[0].label,
            icon: terurut[0].icon,
            persen: terurut[0].persen,
            persenTeks: _formatPersen(terurut[0].persen),
            warna: terurut[0].warna,
            lingkaranIkon: false,
          ),
          const SizedBox(height: 16),
          _hasilRow(
            label: terurut[1].label,
            icon: terurut[1].icon,
            persen: terurut[1].persen,
            persenTeks: _formatPersen(terurut[1].persen),
            warna: terurut[1].warna,
            lingkaranIkon: false,
          ),
          const SizedBox(height: 16),
          _hasilRow(
            label: terurut[2].label,
            icon: terurut[2].icon,
            persen: terurut[2].persen,
            persenTeks: _formatPersen(terurut[2].persen),
            warna: terurut[2].warna,
            lingkaranIkon: false,
          ),
        ],
      ),
    );
  }

  // Kartu Kampus Kandidat: 5 kampus teratas hasil Forward Chaining
  // (FC05/FC06), lengkap dengan peringkat, akreditasi, biaya, beasiswa
  // yang berpotensi diajukan, dan catatan verifikasi bila ada.
  // Kalau tidak ada kandidat, tampilkan status dari backend.
  Widget _kartuKampusKandidat(HasilFc fc) {
    final kandidat = fc.kandidat;
    return _kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulSeksi(Icons.school_outlined, 'Kampus Kandidat'),
          const SizedBox(height: 14),
          if (kandidat.isEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 22, color: primaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    fc.status == 'perlu pendampingan guru BK'
                        ? 'Belum ada kampus yang lolos saringan. Hasil ini perlu dibahas bersama guru BK.'
                        : 'Belum ada kampus kandidat untuk hasil ini.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: darkNavy,
                    ),
                  ),
                ),
              ],
            )
          else
            ...kandidat.map(
              (k) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: badgeColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${k.peringkat}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                k.namaKampus,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: darkNavy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (k.akreditasi != null)
                                    'Akreditasi ${k.akreditasi}',
                                  if (k.estimasiBiayaSemester != null)
                                    _formatRupiah(
                                      k.estimasiBiayaSemester!.toDouble(),
                                    ),
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _ProdiKandidat(
                                kampusId: k.kampusId,
                                jurusanDiminati: input.jurusanDiminati,
                              ),
                              if (k.beasiswaBerpotensi.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: k.beasiswaBerpotensi
                                      .map(
                                        (b) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEAF1FF),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            b.namaBeasiswa,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: primaryColor,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              if (k.perluVerifikasi.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Perlu verifikasi: ${k.perluVerifikasi.join(', ')}.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Tombol bawah (selalu terlihat) + catatan rekomendasi.
  Widget _bottomArea(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.refresh, size: 20),
                    label: const Text(
                      'Analisis Ulang',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: BorderSide(color: primaryColor, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text('Fitur export PDF segera tersedia.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.download, size: 20),
                    label: const Text(
                      'Export PDF',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 16, color: primaryColor),
              const SizedBox(width: 6),
              Text(
                'Hasil analisis ini bersifat rekomendasi.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hasil dari backend; kalau dibuka dari dashboard tanpa isi form,
    // pakai contoh Bab 8 sebagai fallback.
    final hasilPenilaian = hasil ?? _contohBab8;
    final fuzzy = hasilPenilaian.hasilFuzzy;
    final fc = hasilPenilaian.hasilFc;
    final rekomendasiUtama = _rekomendasiUtama(fuzzy);
    final terurut = _hasilTerurut(fuzzy);
    final alasan = _alasanRekomendasi(input, hasilPenilaian);
    final tagline = _taglineUtama(
      rekomendasiUtama,
      _isSeri(fuzzy),
      _perluPendampingan(fc),
    );
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(context),
          Expanded(
            child: CenteredContent(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kartuRekomendasiUtama(
                      rekomendasiUtama,
                      _formatPersen(_persenTertinggi(fuzzy)),
                      tagline,
                    ),
                    const SizedBox(height: 16),
                    _kartuRingkasanHasil(terurut),
                    const SizedBox(height: 16),
                    _kartuInsight(alasan),
                    const SizedBox(height: 16),
                    _kartuNilaiAlternatif(terurut),
                    const SizedBox(height: 16),
                    _kartuKampusKandidat(fc),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          _bottomArea(context),
        ],
      ),
    );
  }
}

// Prodi yang dibuka kampus kandidat: chip kecil, prodi yang cocok
// dengan jurusan pilihan user ditandai dengan latar biru penuh.
// Dimuat dari DB saat kartu ditampilkan. Kalau kampus belum ada data
// prodinya, tampilkan teks netral (bukan kosong).
class _ProdiKandidat extends StatefulWidget {
  const _ProdiKandidat({required this.kampusId, required this.jurusanDiminati});

  final int? kampusId;
  final String jurusanDiminati;

  @override
  State<_ProdiKandidat> createState() => _ProdiKandidatState();
}

class _ProdiKandidatState extends State<_ProdiKandidat> {
  List<String> _prodi = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatProdi();
  }

  Future<void> _muatProdi() async {
    final kampusId = widget.kampusId;
    if (kampusId == null) {
      setState(() => _memuat = false);
      return;
    }
    try {
      final prodi = await KampusService().prodiDiKampus(kampusId);
      if (!mounted) return;
      setState(() {
        _prodi = prodi;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _memuat = false);
    }
  }

  // Pencocokan yang sama seperti FC05 _prodiCocok: normalisasi lalu
  // cocok kalau sama persis atau saling mengandung.
  bool _cocok(String nama) {
    final a = nama.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
    final b = widget.jurusanDiminati
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    return a == b || a.contains(b) || b.contains(a);
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return Text(
        'Memuat prodi...',
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      );
    }
    if (_prodi.isEmpty) {
      return Text(
        'Data prodi belum tersedia',
        style: TextStyle(
          fontSize: 12,
          fontStyle: FontStyle.italic,
          color: Colors.grey.shade600,
        ),
      );
    }
    final cocok = _prodi.where(_cocok).toList();
    final lainnya = _prodi.where((p) => !_cocok(p)).toList();
    final tampil = [...cocok, ...lainnya].take(4).toList();
    final sisa = _prodi.length - tampil.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.school, size: 14, color: Colors.grey.shade600),
            const SizedBox(width: 6),
            const Text(
              'Prodi yang dibuka',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ...tampil.map(
              (nama) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _cocok(nama)
                      ? const Color(0xFF3157C8)
                      : const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  nama,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _cocok(nama)
                        ? Colors.white
                        : const Color(0xFF3157C8),
                  ),
                ),
              ),
            ),
            if (sisa > 0)
              Text(
                '+$sisa prodi lainnya',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
