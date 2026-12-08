import 'package:flutter/material.dart';
import '../models/student_input.dart';
import '../widgets/centered_content.dart';
import '../widgets/page_transition.dart';
import 'campus_screen.dart';
import 'dashboard_screen.dart';
import 'scholarship_screen.dart';

// Data contoh untuk tampilan, dipakai saat membuka Hasil Analisis dari dashboard.
const sampleStudentInput = StudentInput(
  nama: 'Andi Pratama',
  penghasilanAyah: 2500000,
  penghasilanIbu: 1000000,
  nilaiRaport: 75,
  jumlahTanggungan: 5,
  minat: 70,
  kesediaanLuarKota: 60,
);

class ResultScreen extends StatelessWidget {
  final StudentInput input;

  const ResultScreen({super.key, required this.input});

  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color kuliahColor = const Color(0xFF3157C8);
  final Color bekerjaColor = const Color(0xFFF59E0B);
  final Color sambilKerjaColor = const Color(0xFF059669);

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

  // Alasan rekomendasi yang diturunkan dari data input siswa.
  // Persentase di atas tetap contoh statis sampai mesin hitung dibuat.
  List<String> _alasanRekomendasi() {
    final alasan = <String>[];

    if (input.minat >= 70) {
      alasan.add(
        'Minatmu melanjutkan pendidikan tinggi (${input.minat.round()}/100), jadi kuliah tetap menjadi pilihan utama.',
      );
    } else if (input.minat < 40) {
      alasan.add(
        'Minatmu melanjutkan pendidikan masih rendah (${input.minat.round()}/100), sehingga bekerja bisa menjadi pilihan yang realistis.',
      );
    }

    if (input.totalPenghasilanOrtu <= 3500000) {
      alasan.add(
        'Penghasilan orang tuamu ${_formatRupiah(input.totalPenghasilanOrtu)} per bulan, jadi biaya kuliah perlu dibantu dengan bekerja atau beasiswa.',
      );
    }

    if (input.jumlahTanggungan >= 4) {
      alasan.add(
        'Jumlah tanggungan keluargamu cukup besar (${input.jumlahTanggungan} anak), sehingga penghasilan tambahan dari bekerja akan sangat membantu.',
      );
    }

    if (input.kesediaanLuarKota >= 70) {
      alasan.add(
        'Kamu siap merantau (${input.kesediaanLuarKota.round()}/100), jadi pilihan kampus di luar kota terbuka lebar.',
      );
    }

    if (alasan.isEmpty) {
      alasan.add(
        'Datamu menunjukkan kondisi yang cukup seimbang, sehingga kuliah sambil kerja memberi fleksibilitas paling besar.',
      );
    }

    return alasan.take(3).toList();
  }

  Widget _persenBar(String label, double persen, String persenTeks, Color warna) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Text(
                persenTeks,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: warna,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: persen / 100),
            duration: const Duration(milliseconds: 900),
            builder: (context, value, child) {
              return Container(
                height: 12,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: warna,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _dataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text('Hasil Analisis'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: CenteredContent(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul halaman
                Text(
                  'Hasil Analisis untuk ${input.nama}',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

              const SizedBox(height: 8),

              Text(
                'Berikut persentase kecocokan tiap pilihan masa depan berdasarkan data yang kamu isi.',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),

              const SizedBox(height: 20),

              // Kartu rekomendasi utama
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 35,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Rekomendasi Utama',
                      style: TextStyle(fontSize: 13, color: Colors.white),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Kuliah Sambil Kerja',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      '41,33% kecocokan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Berdasarkan datamu, kuliah sambil kerja menjadi pilihan yang paling sesuai saat ini.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Kartu alasan rekomendasi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kenapa rekomendasi ini?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._alasanRekomendasi().map(
                      (alasan) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                alasan,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Rincian persentase
              const Text(
                'Rincian Persentase',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              _persenBar('Kuliah', 36.50, '36,50%', kuliahColor),

              const SizedBox(height: 12),

              _persenBar('Bekerja', 22.17, '22,17%', bekerjaColor),

              const SizedBox(height: 12),

              _persenBar('Kuliah Sambil Kerja', 41.33, '41,33%', sambilKerjaColor),

              const SizedBox(height: 24),

              // Data yang dianalisis
              const Text(
                'Data yang Dianalisis',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _dataRow(
                      'Penghasilan orang tua',
                      _formatRupiah(input.totalPenghasilanOrtu),
                    ),
                    _dataRow(
                      'Nilai raport',
                      '${input.nilaiRaport.toStringAsFixed(0)} / 100',
                    ),
                    _dataRow(
                      'Jumlah tanggungan',
                      '${input.jumlahTanggungan} anak',
                    ),
                    _dataRow(
                      'Minat melanjutkan pendidikan',
                      '${input.minat.round()} / 100',
                    ),
                    _dataRow(
                      'Kesediaan kuliah di luar kota',
                      '${input.kesediaanLuarKota.round()} / 100',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Persentase di atas masih contoh dan akan diganti dengan hasil hitungan Fuzzy Sugeno setelah mesin hitung selesai dibuat.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),

              const SizedBox(height: 24),

              // Tombol rekomendasi kampus
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      slideRoute(const CampusScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Lihat Rekomendasi Kampus',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Tombol rekomendasi beasiswa
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      slideRoute(const ScholarshipScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    side: BorderSide(color: primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Lihat Rekomendasi Beasiswa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Tombol ubah data (kembali ke layar input)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    side: BorderSide(color: primaryColor, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'UBAH DATA',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Tombol kembali ke dashboard
              SizedBox(
                width: double.infinity,
                height: 52,
                child: TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      slideRoute(const DashboardScreen()),
                      (route) => false,
                    );
                  },
                  child: Text(
                    'Kembali ke Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
