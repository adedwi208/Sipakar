import 'package:flutter/material.dart';
import '../widgets/centered_content.dart';

class _Beasiswa {
  final String nama;
  final String deskripsi;
  final String penyedia;
  final String jenjang;
  final String periode;
  final String? catatan;

  const _Beasiswa({
    required this.nama,
    required this.deskripsi,
    required this.penyedia,
    required this.jenjang,
    required this.periode,
    this.catatan,
  });
}

class ScholarshipScreen extends StatefulWidget {
  const ScholarshipScreen({super.key});

  @override
  State<ScholarshipScreen> createState() => _ScholarshipScreenState();
}

class _ScholarshipScreenState extends State<ScholarshipScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);

  static const List<_Beasiswa> _daftarBeasiswa = [
    _Beasiswa(
      nama: 'KIP Kuliah',
      deskripsi:
          'Bantuan biaya kuliah dari pemerintah untuk siswa berprestasi dari keluarga kurang mampu.',
      penyedia: 'Pemerintah',
      jenjang: 'S1',
      periode: 'Pendaftaran mengikuti jadwal SNPMB',
    ),
    _Beasiswa(
      nama: 'Beasiswa Unggulan Kemendikbud',
      deskripsi:
          'Beasiswa dari Kemendikbud untuk siswa berprestasi di jenjang perguruan tinggi.',
      penyedia: 'Kemendikbud',
      jenjang: 'S1',
      periode: 'Umumnya dibuka awal tahun',
    ),
    _Beasiswa(
      nama: 'Beasiswa LPDP',
      deskripsi:
          'Beasiswa dari Lembaga Pengelola Dana Pendidikan untuk melanjutkan studi ke jenjang yang lebih tinggi.',
      penyedia: 'LPDP',
      jenjang: 'S2/S3',
      periode: 'Beberapa gelombang per tahun',
      catatan: 'Umumnya untuk S2/S3',
    ),
    _Beasiswa(
      nama: 'Beasiswa Bank Indonesia',
      deskripsi:
          'Beasiswa dari Bank Indonesia untuk mahasiswa berprestasi di perguruan tinggi mitra.',
      penyedia: 'Bank Indonesia',
      jenjang: 'S1',
      periode: 'Dibuka tiap tahun ajaran baru',
    ),
    _Beasiswa(
      nama: 'Beasiswa Djarum',
      deskripsi:
          'Beasiswa dari Djarum Foundation untuk mahasiswa berprestasi di berbagai perguruan tinggi.',
      penyedia: 'Djarum Foundation',
      jenjang: 'S1',
      periode: 'Dibuka tiap tahun',
    ),
  ];

  static const List<String> _filterJenjang = ['Semua', 'S1', 'S2/S3'];

  String _query = '';
  String _jenjangTerpilih = 'Semua';

  List<_Beasiswa> get _beasiswaTampil {
    return _daftarBeasiswa.where((beasiswa) {
      final cocokJenjang =
          _jenjangTerpilih == 'Semua' || beasiswa.jenjang == _jenjangTerpilih;
      final kataKunci = _query.trim().toLowerCase();
      final cocokCari = kataKunci.isEmpty ||
          beasiswa.nama.toLowerCase().contains(kataKunci) ||
          beasiswa.penyedia.toLowerCase().contains(kataKunci);
      return cocokJenjang && cocokCari;
    }).toList();
  }

  Widget _beasiswaCard(_Beasiswa beasiswa) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.workspace_premium, color: primaryColor, size: 32),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        beasiswa.nama,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                        beasiswa.jenjang,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Text(
                  beasiswa.penyedia,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 6),

                Text(
                  beasiswa.deskripsi,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        beasiswa.periode,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),

                if (beasiswa.catatan != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    beasiswa.catatan!,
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
    );
  }

  Widget _filterChip(String label) {
    final terpilih = _jenjangTerpilih == label;
    return ChoiceChip(
      label: Text(label),
      selected: terpilih,
      showCheckmark: false,
      onSelected: (_) {
        setState(() {
          _jenjangTerpilih = label;
        });
      },
      selectedColor: primaryColor,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: terpilih ? Colors.white : Colors.black87,
      ),
      side: BorderSide(
        color: terpilih ? primaryColor : Colors.grey.shade300,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final beasiswaTampil = _beasiswaTampil;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text('Rekomendasi Beasiswa'),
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
                  'Beasiswa yang Bisa Kamu Coba',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  'Berikut beasiswa yang dapat membantu biaya pendidikanmu berdasarkan kondisimu.',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 16),

                // Pencarian
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _query = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari beasiswa atau penyedia...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Filter jenjang
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final jenjang in _filterJenjang) ...[
                        _filterChip(jenjang),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Daftar beasiswa atau empty state
                if (beasiswaTampil.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      'Tidak ada beasiswa yang cocok dengan pencarianmu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                else
                  ...beasiswaTampil.map(
                    (beasiswa) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _beasiswaCard(beasiswa),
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
