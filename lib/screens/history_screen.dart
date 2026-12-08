import 'package:flutter/material.dart';
import '../widgets/centered_content.dart';

class _Riwayat {
  final String tanggal;
  final String nama;
  final String rekomendasi;
  final String persen;

  const _Riwayat({
    required this.tanggal,
    required this.nama,
    required this.rekomendasi,
    required this.persen,
  });
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);

  static const List<_Riwayat> _daftarRiwayat = [
    _Riwayat(
      tanggal: '8 Desember 2026',
      nama: 'Andi Pratama',
      rekomendasi: 'Kuliah Sambil Kerja',
      persen: '41,33%',
    ),
    _Riwayat(
      tanggal: '2 Desember 2026',
      nama: 'Budi Santoso',
      rekomendasi: 'Kuliah',
      persen: '36,50%',
    ),
  ];

  Widget _riwayatCard(_Riwayat riwayat) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.history, color: primaryColor, size: 32),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  riwayat.nama,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  riwayat.tanggal,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EDFB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${riwayat.rekomendasi} - ${riwayat.persen}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.history, size: 40, color: Colors.grey.shade400),

          const SizedBox(height: 10),

          const Text(
            'Belum Ada Riwayat Analisis',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),

          const SizedBox(height: 5),

          Text(
            'Hasil analisis yang kamu lakukan nantinya '
            'akan ditampilkan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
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
        title: const Text('Riwayat Analisis'),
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
                const Text(
                  'Riwayat Analisismu',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

              const SizedBox(height: 8),

              Text(
                'Daftar analisis yang pernah kamu lakukan sebelumnya.',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),

              const SizedBox(height: 20),

              // Daftar riwayat atau empty state
              if (_daftarRiwayat.isEmpty)
                _emptyState()
              else
                ..._daftarRiwayat.map(
                  (riwayat) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _riwayatCard(riwayat),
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
