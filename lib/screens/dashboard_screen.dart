import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/centered_content.dart';
import '../widgets/page_transition.dart';
import 'campus_screen.dart';
import 'history_screen.dart';
import 'input_data_screen.dart';
import 'login_screen.dart';
import 'result_screen.dart';
import 'scholarship_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);

  void _bukaHalaman(BuildContext context, Widget halaman) {
    Navigator.push(context, slideRoute(halaman));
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon di dalam kotak berwarna primary muda
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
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

      body: SafeArea(
        child: CenteredContent(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(Icons.school, color: primaryColor, size: 35),
                    const SizedBox(width: 10),

                    Text(
                      'NEXTSTEP',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    const Spacer(),

                    IconButton(
                      onPressed: () {
                        AuthService.logout();
                        Navigator.pushReplacement(
                          context,
                          slideRoute(const LoginScreen()),
                        );
                      },
                      icon: const Icon(Icons.logout),
                      tooltip: 'Logout',
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Sapaan pengguna
                Text(
                  'Halo, $nama! 👋',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Siap menentukan langkah terbaik untuk masa depanmu?',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 25),

                // Banner utama
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3157C8), Color(0xFF2748A5)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      // Hiasan lingkaran putih transparan di sudut
                      Positioned(
                        right: -35,
                        top: -35,
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 70,
                        bottom: -55,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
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
                              'Temukan Pilihan Masa Depanmu',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Kenali potensi dirimu dan dapatkan rekomendasi '
                              'antara kuliah, kerja, atau kuliah sambil kerja.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  _bukaHalaman(
                                    context,
                                    const InputDataScreen(),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'MULAI ANALISIS',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Menu utama
                const Text(
                  'Menu Utama',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: [
                    menuCard(
                      context,
                      Icons.assignment_outlined,
                      'Input Data Siswa',
                      'Lengkapi lima variabel penilaian.',
                      () => _bukaHalaman(context, const InputDataScreen()),
                    ),

                    menuCard(
                      context,
                      Icons.analytics_outlined,
                      'Hasil Analisis',
                      'Lihat persentase rekomendasi masa depan.',
                      () => _bukaHalaman(
                        context,
                        const ResultScreen(input: sampleStudentInput),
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
                      () => _bukaHalaman(context, const ScholarshipScreen()),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Riwayat analisis
                const Text(
                  'Riwayat Analisis',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                InkWell(
                  onTap: () => _bukaHalaman(context, const HistoryScreen()),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.history,
                          size: 40,
                          color: Colors.grey.shade400,
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'Belum Ada Riwayat Analisis',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Hasil analisis yang kamu lakukan nantinya '
                          'akan ditampilkan di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: Text(
                    'NEXTSTEP - Your Future Starts Here',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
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
