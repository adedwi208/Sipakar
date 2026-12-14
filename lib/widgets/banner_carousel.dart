import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sipakar/widgets/page_transition.dart';
import 'package:sipakar/screens/input_data_screen.dart';
import 'package:sipakar/screens/scholarship_screen.dart';
import 'package:sipakar/screens/campus_screen.dart';

// Carousel banner di dashboard: 3 slide, geser otomatis tiap 5 detik,
// slide berikutnya sedikit mengintip dari tepi.
// Setiap slide memakai gambar banner full (banner_student, banner_beasiswa,
// banner_kampus) sebagai latar, teks langsung di atas gambar tanpa latar.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  static const int _slideCount = 3;
  static const Color _primary = Color(0xFF3157C8);

  final PageController _pageController = PageController(viewportFraction: 0.90);
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Geser otomatis ke slide berikutnya tiap 5 detik,
    // membungkus ke slide 0 setelah slide terakhir.
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      final nextIndex = (_currentIndex + 1) % _slideCount;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 260,
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: [
              _buildSlide(
                image: 'assets/images/banner_student.png',
                title: 'Temukan Masa Depanmu',
                description:
                    'Kenali potensi dirimu dan raih masa depanmu.',
                buttonLabel: 'MULAI ANALISIS',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    slideRoute(const InputDataScreen()),
                  );
                },
              ),
              _buildSlide(
                image: 'assets/images/banner_beasiswa.png',
                title: 'Raih Beasiswa Impianmu',
                description:
                    'Banyak beasiswa menanti siswa berprestasi.',
                buttonLabel: 'LIHAT BEASISWA',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    slideRoute(const ScholarshipScreen()),
                  );
                },
              ),
              _buildSlide(
                image: 'assets/images/banner_kampus.png',
                title: 'Temukan Kampus Terbaik',
                description:
                    'Jelajahi kampus negeri impianmu di Pulau Jawa.',
                buttonLabel: 'LIHAT KAMPUS',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    slideRoute(const CampusScreen()),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Indikator titik di bawah carousel.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slideCount, (index) {
            final isActive = index == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive ? _primary : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  // Satu slide banner: gambar full sebagai latar, teks + tombol langsung
  // di atas gambar (tanpa latar/panel), bayangan teks biar tetap terbaca.
  Widget _buildSlide({
    required String image,
    required String title,
    required String description,
    required String buttonLabel,
    required VoidCallback onButtonPressed,
  }) {
    // Bayangan lembut di belakang teks supaya terbaca di atas gambar.
    const textShadow = Shadow(
      color: Color.fromRGBO(0, 0, 0, 0.45),
      blurRadius: 6,
      offset: Offset(0, 2),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Gambar banner full.
            Image.asset(
              image,
              fit: BoxFit.cover,
            ),
            // Teks + tombol di bawah, langsung di atas gambar.
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [textShadow],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.4,
                      shadows: [textShadow],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Tombol putih (pill) + panah.
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onButtonPressed,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  buttonLabel,
                                  maxLines: 2,
                                  style: const TextStyle(
                                    color: _primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward,
                                color: _primary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
