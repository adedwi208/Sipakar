import 'package:flutter/material.dart';

// Ilustrasi gedung kampus versi premium, dibuat dari widget (tanpa gambar).
// Dipakai di footer Dashboard, halaman Rekomendasi Kampus, dan halaman
// Rekomendasi Beasiswa. Gedung putih klasik dengan kubah, menara jam,
// bendera merah-putih, sayap kiri-kanan, dan lanskap (matahari, awan,
// burung, pohon, jalan setapak, rumput) di atas latar langit gradasi biru
// yang menyatu dengan ombak bawah. Parameter [overlay] dipakai untuk teks
// banner di atas ilustrasi (Kampus & Beasiswa).
class PremiumCampusIllustration extends StatelessWidget {
  const PremiumCampusIllustration({
    super.key,
    this.height = 280,
    this.overlay,
  });

  final double height;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7FB3FF), Color(0xFF2F6BFF), Color(0xFF3157C8)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Column(
        children: [
          if (overlay != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: overlay,
            ),
          Expanded(child: _buildScene()),
        ],
      ),
    );
  }

  // Adegan langit + gedung + tanah.
  Widget _buildScene() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Matahari.
        Positioned(top: 12, right: 20, child: _buildSun()),
        // Awan.
        Positioned(top: 24, left: 28, child: _buildCloud(62)),
        Positioned(top: 54, right: 70, child: _buildCloud(46)),
        // Burung-burung.
        Positioned(top: 42, left: 118, child: _buildBird()),
        Positioned(top: 28, right: 148, child: _buildBird()),
        // Bintang-bintang kecil.
        const Positioned(
          top: 88,
          left: 52,
          child: Icon(Icons.star, size: 11, color: Colors.white),
        ),
        const Positioned(
          top: 74,
          right: 44,
          child: Icon(Icons.star, size: 9, color: Colors.white),
        ),
        const Positioned(
          top: 58,
          left: 108,
          child: Icon(Icons.star, size: 8, color: Colors.white),
        ),
        // Buku terbuka melayang (kiri) & topi wisuda melayang (kanan).
        Positioned(
          top: 116,
          left: 28,
          child: Transform.rotate(
            angle: -0.22,
            child: const Icon(Icons.menu_book, size: 36, color: Colors.white),
          ),
        ),
        Positioned(
          top: 104,
          right: 28,
          child: Transform.rotate(
            angle: 0.18,
            child: const Icon(Icons.school, size: 28, color: Colors.white),
          ),
        ),
        // Tanah / rumput.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 30,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3CB371), Color(0xFF2E9E5B)],
              ),
            ),
          ),
        ),
        // Jalan setapak dari tangga ke bawah.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 30,
          child: Center(
            child: Container(
              width: 40,
              height: 30,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
        ),
        // Pohon kiri & kanan.
        Positioned(left: 12, bottom: 26, child: _buildTree()),
        Positioned(right: 12, bottom: 26, child: _buildTree()),
        // Gedung kampus (tengah, menempel di tanah).
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildWing(),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Bendera merah-putih di atas kubah.
                    _buildFlag(),
                    // Kubah.
                    Container(
                      width: 56,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                    ),
                    // Menara + jam.
                    Container(
                      width: 48,
                      height: 22,
                      color: Colors.white,
                      child: Center(child: _buildClock()),
                    ),
                    // Atap segitiga (pedimen) + medali lingkaran.
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipPath(
                          clipper: _TriangleClipper(),
                          child: Container(
                            width: 170,
                            height: 30,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          bottom: 5,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Color(0xFF3157C8),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Badan gedung: 4 kolom + pintu besar + jendela lengkung.
                    Container(
                      width: 170,
                      height: 72,
                      color: Colors.white,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                4,
                                (_) => Container(
                                  width: 10,
                                  height: 56,
                                  color: const Color(0xFFDCE7FF),
                                ),
                              ),
                            ),
                          ),
                          // Jendela lengkung kiri & kanan.
                          Positioned(
                            left: 7,
                            top: 14,
                            child: Container(
                              width: 13,
                              height: 17,
                              decoration: const BoxDecoration(
                                color: Color(0xFF3157C8),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(7),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 7,
                            top: 14,
                            child: Container(
                              width: 13,
                              height: 17,
                              decoration: const BoxDecoration(
                                color: Color(0xFF3157C8),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(7),
                                ),
                              ),
                            ),
                          ),
                          // Pintu besar (pintu ganda).
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Center(
                              child: Container(
                                width: 28,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1B2A52),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(14),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 13,
                                      top: 6,
                                      bottom: 0,
                                      width: 2,
                                      child: Container(
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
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
                    ),
                    // Tangga (3 anak tangga).
                    Container(width: 190, height: 7, color: Colors.white),
                    Container(
                      width: 208,
                      height: 7,
                      color: const Color(0xFFDCE7FF),
                    ),
                    Container(width: 226, height: 7, color: Colors.white),
                  ],
                ),
                _buildWing(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSun() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: Color(0xFFFFD54F),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildCloud(double width) {
    return Container(
      width: width,
      height: 16,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildBird() {
    return SizedBox(
      width: 18,
      height: 8,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Transform.rotate(
              angle: 0.5,
              child: Container(width: 10, height: 2, color: Colors.white),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(width: 10, height: 2, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTree() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFF34A853),
            shape: BoxShape.circle,
          ),
        ),
        Container(width: 6, height: 16, color: const Color(0xFF7A4A21)),
      ],
    );
  }

  Widget _buildFlag() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 3, height: 20, color: Colors.white),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 20, height: 6, color: const Color(0xFFCE1126)),
            Container(width: 20, height: 6, color: Colors.white),
          ],
        ),
      ],
    );
  }

  Widget _buildClock() {
    return SizedBox(
      width: 16,
      height: 16,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF3157C8),
                width: 1.5,
              ),
            ),
          ),
          // Jarum jam (ke atas).
          Positioned(
            left: 7,
            top: 2,
            width: 2,
            height: 6,
            child: Container(color: const Color(0xFF1B2A52)),
          ),
          // Jarum menit (miring).
          Positioned(
            left: 8,
            top: 7,
            width: 2,
            height: 5,
            child: Transform.rotate(
              angle: 1.1,
              alignment: Alignment.bottomCenter,
              child: Container(color: const Color(0xFF1B2A52)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWing() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Atap segitiga kecil.
        ClipPath(
          clipper: _TriangleClipper(),
          child: Container(
            width: 48,
            height: 12,
            color: const Color(0xFFDCE7FF),
          ),
        ),
        // Badan sayap + 4 jendela.
        Container(
          width: 48,
          height: 42,
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    width: 9,
                    height: 11,
                    color: const Color(0xFF3157C8),
                  ),
                  Container(
                    width: 9,
                    height: 11,
                    color: const Color(0xFF3157C8),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    width: 9,
                    height: 11,
                    color: const Color(0xFF3157C8),
                  ),
                  Container(
                    width: 9,
                    height: 11,
                    color: const Color(0xFF3157C8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Pemotong segitiga untuk atap gedung (pedimen) dan atap sayap.
class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
