import 'package:flutter/material.dart';
import '../widgets/centered_content.dart';

class _Kampus {
  final String nama;
  final String kota;
  final String jenis;
  final String akreditasi;
  final String ukt;

  const _Kampus({
    required this.nama,
    required this.kota,
    required this.jenis,
    required this.akreditasi,
    required this.ukt,
  });
}

class CampusScreen extends StatefulWidget {
  const CampusScreen({super.key});

  @override
  State<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends State<CampusScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);

  static const List<_Kampus> _daftarKampus = [
    _Kampus(
      nama: 'Universitas Indonesia',
      kota: 'Depok',
      jenis: 'Negeri',
      akreditasi: 'Akreditasi A',
      ukt: 'UKT mulai Rp500.000/semester',
    ),
    _Kampus(
      nama: 'Universitas Gadjah Mada',
      kota: 'Yogyakarta',
      jenis: 'Negeri',
      akreditasi: 'Akreditasi A',
      ukt: 'UKT mulai Rp500.000/semester',
    ),
    _Kampus(
      nama: 'Institut Teknologi Bandung',
      kota: 'Bandung',
      jenis: 'Negeri',
      akreditasi: 'Akreditasi A',
      ukt: 'UKT mulai Rp500.000/semester',
    ),
    _Kampus(
      nama: 'Universitas Padjadjaran',
      kota: 'Bandung',
      jenis: 'Negeri',
      akreditasi: 'Akreditasi A',
      ukt: 'UKT mulai Rp500.000/semester',
    ),
    _Kampus(
      nama: 'Universitas Brawijaya',
      kota: 'Malang',
      jenis: 'Negeri',
      akreditasi: 'Akreditasi A',
      ukt: 'UKT mulai Rp500.000/semester',
    ),
    _Kampus(
      nama: 'Universitas Negeri Jakarta',
      kota: 'Jakarta',
      jenis: 'Negeri',
      akreditasi: 'Akreditasi A',
      ukt: 'UKT mulai Rp500.000/semester',
    ),
  ];

  static const List<String> _filterKota = [
    'Semua',
    'Jakarta',
    'Yogyakarta',
    'Bandung',
    'Malang',
  ];

  String _query = '';
  String _kotaTerpilih = 'Semua';

  List<_Kampus> get _kampusTampil {
    return _daftarKampus.where((kampus) {
      final cocokKota =
          _kotaTerpilih == 'Semua' || kampus.kota == _kotaTerpilih;
      final kataKunci = _query.trim().toLowerCase();
      final cocokCari = kataKunci.isEmpty ||
          kampus.nama.toLowerCase().contains(kataKunci) ||
          kampus.kota.toLowerCase().contains(kataKunci);
      return cocokKota && cocokCari;
    }).toList();
  }

  Widget _kampusCard(_Kampus kampus) {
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
          Icon(Icons.school, color: primaryColor, size: 32),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        kampus.nama,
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
                        kampus.jenis,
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
                  '${kampus.kota} • ${kampus.akreditasi}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 6),

                Text(
                  kampus.ukt,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final terpilih = _kotaTerpilih == label;
    return ChoiceChip(
      label: Text(label),
      selected: terpilih,
      showCheckmark: false,
      onSelected: (_) {
        setState(() {
          _kotaTerpilih = label;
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
    final kampusTampil = _kampusTampil;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text('Rekomendasi Kampus'),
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
                  'Kampus yang Sesuai Untukmu',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  'Berikut kampus negeri yang dapat menjadi pilihan berdasarkan hasil analisismu.',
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
                    hintText: 'Cari kampus atau kota...',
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

                // Filter kota
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final kota in _filterKota) ...[
                        _filterChip(kota),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Daftar kampus atau empty state
                if (kampusTampil.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      'Tidak ada kampus yang cocok dengan pencarianmu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                else
                  ...kampusTampil.map(
                    (kampus) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _kampusCard(kampus),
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
