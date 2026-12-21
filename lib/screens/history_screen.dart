import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/riwayat_service.dart';
import '../widgets/centered_content.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color darkNavy = const Color(0xFF1B2A52);

  // Riwayat asli dari SQLite lokal (RiwayatService backend Ade).
  // Nama yang tampil adalah nama akun (users.nama): nama, kelas, dan
  // sekolah dari form Input tidak disimpan ke tabel input_penilaian.
  List<RiwayatPenilaian> _daftarRiwayat = [];
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
  }

  Future<void> _muatRiwayat() async {
    final usersId = AuthService.currentUserId;
    if (usersId == null) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
      });
      return;
    }
    try {
      final riwayat = await RiwayatService().riwayat(usersId);
      if (!mounted) return;
      setState(() {
        _daftarRiwayat = riwayat;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = 'Gagal memuat riwayat: $e';
        _memuat = false;
      });
    }
  }

  // Label singkat status rekomendasi untuk pill di kartu riwayat.
  String _labelStatus(String status) {
    switch (status) {
      case 'perlu pendampingan guru BK':
        return 'Perlu\nPendampingan';
      case 'seri - dibahas dengan guru BK':
        return 'Seri';
      case 'kandidat perlu verifikasi data kampus':
        return 'Perlu\nVerifikasi';
      default:
        return 'Direkomendasikan';
    }
  }

  // Header gradasi biru, sudut bawah membulat, topi wisuda dekoratif.
  Widget _header(BuildContext context) {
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
                      'Riwayat Analisis',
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

  // Ilustrasi hero: papan klip + grafik + jam + bintang.
  Widget _ilustrasiHero() {
    return SizedBox(
      width: 110,
      height: 120,
      child: Stack(
        children: [
          // Papan klip dengan grafik.
          Positioned(
            left: 6,
            top: 4,
            child: Container(
              width: 84,
              height: 104,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: primaryColor, width: 2),
              ),
              child: Column(
                children: [
                  // Penjepit papan klip.
                  Container(
                    width: 28,
                    height: 10,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(6),
                        bottomRight: Radius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Icon(
                    Icons.bar_chart,
                    size: 44,
                    color: primaryColor,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 52,
                    height: 6,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 36,
                    height: 6,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Jam (lingkaran) menempel di kanan bawah papan klip.
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: primaryColor, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.access_time,
                size: 24,
                color: primaryColor,
              ),
            ),
          ),
          // Bintang hias.
          const Positioned(
            right: 6,
            top: 0,
            child: Icon(
              Icons.auto_awesome,
              size: 16,
              color: Color(0xFFF59E0B),
            ),
          ),
          const Positioned(
            left: 0,
            top: 22,
            child: Icon(
              Icons.star,
              size: 12,
              color: Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }

  // Hero: ilustrasi + judul + subtitle.
  Widget _hero() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _ilustrasiHero(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat Analisismu',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Daftar analisis yang pernah kamu lakukan sebelumnya.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Satu statistik kecil di bawah kartu riwayat.
  Widget _miniStat(IconData icon, String label, double persen) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF1FF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: primaryColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  RiwayatPenilaian.formatPersen(persen),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B2A52),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Kartu riwayat: nama + tanggal + status + hasil utama + 3 statistik.
  Widget _riwayatCard(RiwayatPenilaian riwayat) {
    final ikonUtama = riwayat.rekomendasiFuzzy.contains('Bekerja') &&
            !riwayat.rekomendasiFuzzy.startsWith('Kuliah')
        ? Icons.work_outline
        : Icons.school;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border(
          left: BorderSide(color: primaryColor, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris atas: ikon kalender + nama/tanggal + status + chevron.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF1FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_month_outlined,
                  size: 24,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      riwayat.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B2A52),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            riwayat.tanggal,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Pill status.
              Flexible(
                child: Container(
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
                      Icons.history,
                      size: 15,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _labelStatus(riwayat.status),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.chevron_right,
                color: primaryColor,
                size: 20,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Panel hasil utama.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  ikonUtama,
                  size: 48,
                  color: primaryColor,
                ),
                const SizedBox(width: 14),
                Container(
                  width: 2,
                  height: 48,
                  color: primaryColor.withValues(alpha: 0.35),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        riwayat.rekomendasiFuzzy,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        RiwayatPenilaian.formatPersen(riwayat.persenUtama),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Tiga statistik kecil.
          Row(
            children: [
              _miniStat(Icons.school, 'Kuliah', riwayat.persenKuliah),
              _miniStat(Icons.work, 'Bekerja', riwayat.persenBekerja),
              _miniStat(
                Icons.attach_money,
                'KSK',
                riwayat.persenKsk,
              ),
            ],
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
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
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

  // Dekorasi bawah: topi wisuda + buku + grafik (biru muda, samar).
  Widget _footerDecoration() {
    final warna = primaryColor.withValues(alpha: 0.18);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Icon(Icons.menu_book, size: 64, color: warna),
        const SizedBox(width: 16),
        Icon(Icons.school, size: 88, color: warna),
        const SizedBox(width: 16),
        Icon(Icons.bar_chart, size: 64, color: warna),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(context),
          Expanded(
            child: SafeArea(
              top: false,
              child: CenteredContent(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero
                      _hero(),

                      const SizedBox(height: 20),

                      // Daftar riwayat, loading, galat, atau empty state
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
                            _galat ?? 'Gagal memuat riwayat.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        )
                      else if (_daftarRiwayat.isEmpty)
                        _emptyState()
                      else
                        ..._daftarRiwayat.map(
                          (riwayat) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _riwayatCard(riwayat),
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Dekorasi bawah
                      _footerDecoration(),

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
