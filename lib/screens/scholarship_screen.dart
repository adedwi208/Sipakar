import 'package:flutter/material.dart';
import '../models/beasiswa_model.dart';
import '../services/beasiswa_service.dart';
import '../utils/badge.dart';
import '../widgets/centered_content.dart';
import '../widgets/footer_icon_decoration.dart';

class ScholarshipScreen extends StatefulWidget {
  const ScholarshipScreen({super.key});

  @override
  State<ScholarshipScreen> createState() => _ScholarshipScreenState();
}

class _ScholarshipScreenState extends State<ScholarshipScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color darkNavy = const Color(0xFF1B2A52);

  // Data beasiswa dari SQLite lokal (BeasiswaService backend Ade):
  // 9 beasiswa, semuanya dalam negeri (tidak ada LPDP di DB).
  // DB tidak punya kolom periode pendaftaran, jadi pill bawah kartu
  // menampilkan penyelenggara, bukan periode.
  List<Beasiswa> _semuaBeasiswa = [];
  bool _memuat = true;
  String? _galat;

  static const List<String> _filterKategori = [
    'Semua',
    'Dalam Negeri',
    'Luar Negeri',
  ];

  String _query = '';
  String _kategoriTerpilih = 'Semua';

  @override
  void initState() {
    super.initState();
    _muatBeasiswa();
  }

  Future<void> _muatBeasiswa() async {
    try {
      final beasiswa = await BeasiswaService().semuaBeasiswa();
      if (!mounted) return;
      setState(() {
        _semuaBeasiswa = beasiswa;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = 'Gagal memuat data beasiswa: $e';
        _memuat = false;
      });
    }
  }

  // Semua beasiswa di DB adalah dalam negeri; filter 'Luar Negeri'
  // sengaja menghasilkan daftar kosong (jujur terhadap data).
  String _kategoriBeasiswa(Beasiswa beasiswa) => 'Dalam Negeri';

  // DB jenis: 'pemerintah', 'pemerintah/BUMN', 'swasta',
  // 'swasta/yayasan', 'swasta/BUMN', 'swasta/kampus'.
  String _labelJenis(Beasiswa beasiswa) {
    final jenis = (beasiswa.jenis ?? '').toLowerCase();
    return jenis.startsWith('pemerintah') ? 'Pemerintah' : 'Swasta';
  }

  // Deskripsi singkat dari syarat_ringkas (segmen pertama, dipotong
  // 140 karakter). DB tidak punya kolom deskripsi terpisah.
  String _deskripsiBeasiswa(Beasiswa beasiswa) {
    final syarat = (beasiswa.syaratRingkas ?? '').trim();
    if (syarat.isEmpty) {
      final penyelenggara = (beasiswa.penyelenggara ?? '').trim();
      return penyelenggara.isEmpty
          ? 'Beasiswa untuk mahasiswa.'
          : 'Beasiswa dari $penyelenggara.';
    }
    final pertama = syarat.split(' | ').first.trim();
    if (pertama.length <= 140) return pertama;
    return '${pertama.substring(0, 140)}…';
  }

  List<Beasiswa> get _beasiswaTampil {
    return _semuaBeasiswa.where((beasiswa) {
      final cocokKategori = _kategoriTerpilih == 'Semua' ||
          _kategoriBeasiswa(beasiswa) == _kategoriTerpilih;
      final kataKunci = _query.trim().toLowerCase();
      final cocokCari = kataKunci.isEmpty ||
          beasiswa.namaBeasiswa.toLowerCase().contains(kataKunci) ||
          (beasiswa.jenis ?? '').toLowerCase().contains(kataKunci) ||
          (beasiswa.penyelenggara ?? '').toLowerCase().contains(kataKunci);
      return cocokKategori && cocokCari;
    }).toList();
  }

  IconData _ikonFilter(String kategori) {
    switch (kategori) {
      case 'Semua':
        return Icons.grid_view_rounded;
      case 'Dalam Negeri':
        return Icons.home_outlined;
      case 'Luar Negeri':
        return Icons.public_outlined;
      default:
        return Icons.grid_view_rounded;
    }
  }

  // Header gradasi biru, sudut bawah membulat, topi wisuda dekoratif.
  Widget _header() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2F6BFF), Color(0xFF3157C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        children: [
          // Lingkaran dekoratif kanan atas.
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          // Topi wisuda dekoratif (seperti mockup).
          Positioned(
            top: -14,
            right: 8,
            child: Transform.rotate(
              angle: 0.12,
              child: Icon(
                Icons.school,
                size: 88,
                color: darkNavy.withValues(alpha: 0.45),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(context),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.arrow_back,
                          color: Color(0xFF3157C8),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Rekomendasi Beasiswa',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Spacer agar judul tetap di tengah.
                  const SizedBox(width: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Chip filter kategori dengan ikon, bentuk pill.
  Widget _filterChip(String label) {
    final terpilih = _kategoriTerpilih == label;
    final warnaIkon = terpilih ? Colors.white : primaryColor;
    return Material(
      color: terpilih ? primaryColor : Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() {
            _kategoriTerpilih = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: terpilih ? primaryColor : const Color(0xFFE0E0E0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_ikonFilter(label), size: 16, color: warnaIkon),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: terpilih ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Pill kategori: Dalam Negeri (biru) / Luar Negeri (ungu).
  Widget _pillKategori(String kategori) {
    final isLuar = kategori == 'Luar Negeri';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color:
            isLuar ? const Color(0xFFF3E8FF) : const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        kategori,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isLuar ? const Color(0xFF7C3AED) : primaryColor,
        ),
      ),
    );
  }

  // Kartu beasiswa: logo + nama + pill kategori + jenis + deskripsi
  // + pill penyelenggara.
  Widget _beasiswaCard(Beasiswa beasiswa) {
    final kategori = _kategoriBeasiswa(beasiswa);
    final jenis = _labelJenis(beasiswa);
    final deskripsi = _deskripsiBeasiswa(beasiswa);
    final penyelenggara = (beasiswa.penyelenggara ?? '').trim();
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo beasiswa (badge inisial warna khas).
          CircleAvatar(
            radius: 28,
            backgroundColor: warnaBadge(beasiswa.id),
            child: Text(
              inisialDariNama(beasiswa.namaBeasiswa),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Info beasiswa.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama + pill kategori + chevron.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        beasiswa.namaBeasiswa,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B2A52),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _pillKategori(kategori),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      color: primaryColor,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Bintang + jenis beasiswa.
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Beasiswa $jenis',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Deskripsi.
                Text(
                  deskripsi,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                // Penyelenggara pill.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF1FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.business_outlined,
                        size: 14,
                        color: primaryColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          penyelenggara.isEmpty
                              ? 'Penyelenggara belum tersedia'
                              : 'Penyelenggara: $penyelenggara',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Footer: dekorasi tiga ikon biru muda (buku, topi wisuda, grafik),
  // seperti dekorasi bawah halaman Riwayat.
  Widget _bannerCard() {
    return const FooterIconDecoration();
  }

  @override
  Widget build(BuildContext context) {
    final beasiswaTampil = _beasiswaTampil;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: SafeArea(
              top: false,
              child: CenteredContent(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pencarian
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          onChanged: (value) {
                            setState(() {
                              _query = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Cari Beasiswa...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Filter kategori
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final kategori in _filterKategori) ...[
                              _filterChip(kategori),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Daftar beasiswa, loading, galat, atau empty state
                      if (_memuat)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.black.withValues(alpha: 0.06),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_galat != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.black.withValues(alpha: 0.06),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Text(
                            _galat ?? 'Gagal memuat data beasiswa.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        )
                      else if (beasiswaTampil.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.black.withValues(alpha: 0.06),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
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

                      const SizedBox(height: 8),

                      // Banner ajakan di bawah daftar
                      _bannerCard(),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
