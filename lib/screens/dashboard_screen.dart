import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/riwayat_service.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/centered_content.dart';
import '../widgets/footer_icon_decoration.dart';
import '../widgets/page_transition.dart';
import 'campus_screen.dart';
import 'history_screen.dart';
import 'input_data_screen.dart';
import 'login_screen.dart';
import 'scholarship_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color darkNavy = const Color(0xFF1B2A52);
  final Color subtitleGrey = const Color(0xFF5A6478);
  final Color badgeColor = const Color(0xFFEAF1FF);

  // Jumlah riwayat penilaian milik user yang login (dari SQLite).
  int _jumlahRiwayat = 0;
  bool _memuatRiwayat = true;

  @override
  void initState() {
    super.initState();
    _muatJumlahRiwayat();
  }

  Future<void> _muatJumlahRiwayat() async {
    final usersId = AuthService.currentUserId;
    if (usersId == null) {
      if (!mounted) return;
      setState(() {
        _memuatRiwayat = false;
      });
      return;
    }
    try {
      final jumlah = await RiwayatService().jumlahRiwayat(usersId);
      if (!mounted) return;
      setState(() {
        _jumlahRiwayat = jumlah;
        _memuatRiwayat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memuatRiwayat = false;
      });
    }
  }

  void _bukaHalaman(BuildContext context, Widget halaman) {
    Navigator.push(context, slideRoute(halaman));
  }

  // Aksen garis biru miring di kanan sapaan.
  Widget _accentLine(double height) {
    return Transform.rotate(
      angle: -0.45,
      child: Container(
        width: 4,
        height: height,
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  // Judul seksi dengan garis biru di kiri.
  Widget _sectionHeader(String title, {Widget? trailing}) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: darkNavy,
          ),
        ),
        if (trailing != null) ...[
          const Spacer(),
          trailing,
        ],
      ],
    );
  }

  Widget menuCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon di dalam kotak biru muda.
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: darkNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: subtitleGrey),
            ),
            const Spacer(),
            // Tombol panah di kanan bawah.
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF1FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward,
                  color: primaryColor,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String nama = AuthService.currentUserName ?? 'Siswa';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Latar gradasi biru muda.
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFDEE9FF), Color(0xFFF5F6FF)],
              ),
            ),
          ),

          // Blob biru kanan atas.
          Positioned(
            top: -90,
            right: -90,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Gelombang biru bawah (ombak).
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 100,
            child: ClipPath(
              clipper: _BottomWaveClipper(),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      primaryColor.withValues(alpha: 0.32),
                      primaryColor.withValues(alpha: 0.20),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Watermark topi wisuda kanan bawah.
          Positioned(
            bottom: 8,
            right: 12,
            child: Icon(
              Icons.school,
              size: 140,
              color: Colors.white.withValues(alpha: 0.30),
            ),
          ),

          // Konten (carousel full-width, sisanya pakai padding horizontal).
          SafeArea(
            child: CenteredContent(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: logo + tombol logout.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.30),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.school,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NEXTSTEP',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              const Text(
                                'Your Future Starts Here',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Tombol logout (kotak putih).
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  AuthService.logout();
                                  Navigator.pushReplacement(
                                    context,
                                    slideRoute(const LoginScreen()),
                                  );
                                },
                                child: Icon(
                                  Icons.logout,
                                  color: primaryColor,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Sapaan pengguna + aksen garis biru.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Halo, $nama!',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: darkNavy,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _accentLine(12),
                                const SizedBox(width: 5),
                                _accentLine(18),
                                const SizedBox(width: 5),
                                _accentLine(12),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Siap menentukan langkah terbaik untuk masa depanmu?',
                        style: TextStyle(fontSize: 15, color: subtitleGrey),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Banner carousel full-width (swipeable, 3 slide,
                    // auto-slide 5 detik).
                    const BannerCarousel(),

                    const SizedBox(height: 28),

                    // Menu utama.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _sectionHeader(
                        'Menu Utama',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lihat Semua',
                              style: TextStyle(
                                fontSize: 14,
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: primaryColor,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                        children: [
                          menuCard(
                            context,
                            Icons.assignment_outlined,
                            'Input Data Siswa',
                            'Lengkapi empat variabel penilaian.',
                            () =>
                                _bukaHalaman(context, const InputDataScreen()),
                          ),

                          menuCard(
                            context,
                            Icons.analytics_outlined,
                            'Hasil Analisis',
                            'Lihat persentase rekomendasi masa depan.',
                            () => _bukaHalaman(
                              context,
                              _jumlahRiwayat == 0
                                  ? const InputDataScreen()
                                  : const HistoryScreen(),
                            ),
                          ),

                          menuCard(
                            context,
                            Icons.school_outlined,
                            'Rekomendasi Kampus',
                            'Temukan kampus yang sesuai.',
                            () => _bukaHalaman(context, const CampusScreen()),
                          ),

                          menuCard(
                            context,
                            Icons.workspace_premium_outlined,
                            'Rekomendasi Beasiswa',
                            'Temukan peluang bantuan pendidikan.',
                            () => _bukaHalaman(
                              context,
                              const ScholarshipScreen(),
                            ),
                          ),

                          menuCard(
                            context,
                            Icons.history_outlined,
                            'Riwayat Penilaian',
                            'Lihat hasil penilaianmu sebelumnya.',
                            () => _bukaHalaman(context, const HistoryScreen()),
                          ),

                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Riwayat analisis.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _sectionHeader('Riwayat Analisis'),
                    ),

                    const SizedBox(height: 16),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: InkWell(
                        onTap: () =>
                            _bukaHalaman(context, const HistoryScreen()),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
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
                              // Ikon jam di tengah, diapit garis horizontal.
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 2,
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFEAF1FF),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.history,
                                      size: 30,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      height: 2,
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              Text(
                                _memuatRiwayat
                                    ? 'Memuat riwayat...'
                                    : _jumlahRiwayat == 0
                                        ? 'Belum Ada Riwayat Analisis'
                                        : 'Kamu sudah melakukan $_jumlahRiwayat analisis',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: darkNavy,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                _jumlahRiwayat == 0
                                    ? 'Hasil analisis yang kamu lakukan nantinya '
                                        'akan ditampilkan di sini.'
                                    : 'Ketuk untuk melihat semua hasil penilaianmu.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: subtitleGrey,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Footer: dekorasi tiga ikon biru muda (buku, topi
                    // wisuda, grafik), sama seperti halaman Kampus/Beasiswa.
                    const FooterIconDecoration(),

                    const SizedBox(height: 16),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Center(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'NEXTSTEP',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              TextSpan(
                                text: ' · Your Future Starts Here',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Pemotong gelombang untuk ornamen ombak di bawah layar (sama seperti login).
class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.3,
      size.width * 0.5,
      size.height * 0.55,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.9,
      size.width,
      size.height * 0.6,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
