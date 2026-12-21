import 'package:flutter/material.dart';
import '../models/kampus_model.dart';
import '../services/kampus_service.dart';
import '../utils/badge.dart';
import '../widgets/centered_content.dart';
import '../widgets/footer_icon_decoration.dart';

class CampusScreen extends StatefulWidget {
  const CampusScreen({super.key});

  @override
  State<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends State<CampusScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color darkNavy = const Color(0xFF1B2A52);

  // Data kampus dari SQLite lokal (KampusService backend Ade).
  // Pilihan kampus hanya Pulau Jawa (33 kampus di DB: Jakarta,
  // Yogyakarta, Bandung, Malang).
  List<Kampus> _semuaKampus = [];
  List<String> _filterKota = const ['Semua'];
  // Pemetaan prodi per kampus_id (dimuat sekali, bukan per kartu).
  Map<int, List<String>> _prodiPerKampus = {};
  bool _memuat = true;
  String? _galat;

  String _query = '';
  String _kotaTerpilih = 'Semua';

  @override
  void initState() {
    super.initState();
    _muatKampus();
  }

  Future<void> _muatKampus() async {
    try {
      final service = KampusService();
      final kampus = await service.semuaKampus();
      final kota = await service.daftarKota();
      final prodi = await service.prodiSemuaKampus();
      if (!mounted) return;
      setState(() {
        _semuaKampus = kampus;
        _filterKota = ['Semua', ...kota];
        _prodiPerKampus = prodi;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = 'Gagal memuat data kampus: $e';
        _memuat = false;
      });
    }
  }

  List<Kampus> get _kampusTampil {
    return _semuaKampus.where((kampus) {
      final cocokKota =
          _kotaTerpilih == 'Semua' || kampus.kota == _kotaTerpilih;
      final kataKunci = _query.trim().toLowerCase();
      final cocokCari = kataKunci.isEmpty ||
          kampus.namaKampus.toLowerCase().contains(kataKunci) ||
          (kampus.kota ?? '').toLowerCase().contains(kataKunci);
      return cocokKota && cocokCari;
    }).toList();
  }

  // Daftar tampil tanpa filter/pencarian (untuk badge Rekomendasi Utama).
  bool get _tampilSemua =>
      _kotaTerpilih == 'Semua' && _query.trim().isEmpty;

  IconData _ikonFilter(String kota) {
    switch (kota) {
      case 'Semua':
        return Icons.grid_view_rounded;
      case 'Jakarta':
        return Icons.location_on_outlined;
      case 'Yogyakarta':
        return Icons.account_balance_outlined;
      case 'Bandung':
        return Icons.location_city_outlined;
      case 'Malang':
        return Icons.apartment_outlined;
      default:
        return Icons.location_on_outlined;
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
                      'Rekomendasi Kampus',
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

  // Chip filter kota dengan ikon, bentuk pill.
  Widget _filterChip(String label) {
    final terpilih = _kotaTerpilih == label;
    final warnaIkon = terpilih ? Colors.white : primaryColor;
    return Material(
      color: terpilih ? primaryColor : Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() {
            _kotaTerpilih = label;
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

  // Tombol Lihat Detail (outline pill).
  Widget _tombolDetail(Kampus kampus) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Detail ${kampus.namaKampus} segera tersedia.'),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryColor, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Lihat Detail',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.chevron_right, color: primaryColor, size: 16),
          ],
        ),
      ),
    );
  }

  // Prodi yang dibuka kampus: maksimal 3 chip + "+N prodi lainnya".
  // Kalau kampus belum ada data prodinya di DB, tampilkan teks netral.
  Widget _prodiChips(Kampus kampus) {
    final prodi = _prodiPerKampus[kampus.id] ?? const [];
    if (prodi.isEmpty) {
      return Text(
        'Data prodi belum tersedia',
        style: TextStyle(
          fontSize: 12,
          fontStyle: FontStyle.italic,
          color: Colors.grey.shade600,
        ),
      );
    }
    final tampil = prodi.take(3).toList();
    final sisa = prodi.length - tampil.length;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...tampil.map(
          (nama) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              nama,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primaryColor,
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
    );
  }

  // Kartu kampus: logo + nama + centang + kota/akreditasi + UKT + Detail.
  // Badge "Rekomendasi Utama" hanya di kartu pertama saat daftar penuh.
  Widget _kampusCard(Kampus kampus, {bool isUtama = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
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
              // Logo kampus (badge inisial warna khas).
              CircleAvatar(
                radius: 28,
                backgroundColor: warnaBadge(kampus.id),
                child: Text(
                  inisialDariNama(kampus.namaKampus),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info kampus.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama + centang terverifikasi + tombol Detail.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  kampus.namaKampus,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B2A52),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.verified,
                                  color: primaryColor,
                                  size: 17,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _tombolDetail(kampus),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Kota | Akreditasi (satu baris).
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          kampus.kota ?? '-',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '|',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          kampus.akreditasi == null
                              ? 'Akreditasi belum tersedia'
                              : 'Akreditasi ${kampus.akreditasi}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // UKT pill.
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
                            Icons.account_balance_wallet,
                            size: 14,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              kampus.labelBiaya,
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
                    const SizedBox(height: 8),
                    _prodiChips(kampus),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Badge Rekomendasi Utama (menempel di tepi atas kartu).
        if (isUtama)
          Positioned(
            top: -10,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: Colors.white, size: 12),
                  SizedBox(width: 4),
                  Text(
                    'Rekomendasi Utama',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // Footer: dekorasi tiga ikon biru muda (buku, topi wisuda, grafik),
  // seperti dekorasi bawah halaman Riwayat.
  Widget _bannerBawah() {
    return const FooterIconDecoration();
  }

  @override
  Widget build(BuildContext context) {
    final kampusTampil = _kampusTampil;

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
                            hintText: 'Cari kampus...',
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

                      // Daftar kampus, loading, galat, atau empty state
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
                            _galat ?? 'Gagal memuat data kampus.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        )
                      else if (kampusTampil.isEmpty)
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
                            'Tidak ada kampus yang cocok dengan pencarianmu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        )
                      else
                        ...kampusTampil.asMap().entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _kampusCard(
                              entry.value,
                              isUtama: _tampilSemua && entry.key == 0,
                            ),
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Banner bawah
                      _bannerBawah(),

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
