import 'package:flutter/material.dart';

// Dekorasi footer minimal: tiga ikon biru muda (buku terbuka, topi wisuda,
// grafik batang) di atas latar terang, seperti dekorasi bawah halaman
// Riwayat. Dipakai sebagai footer halaman Rekomendasi Kampus dan
// Rekomendasi Beasiswa.
class FooterIconDecoration extends StatelessWidget {
  const FooterIconDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    const iconColor = Color(0xFFD6E4FF);
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(Icons.menu_book, size: 68, color: iconColor),
          SizedBox(width: 32),
          Icon(Icons.school, size: 100, color: iconColor),
          SizedBox(width: 32),
          Icon(Icons.bar_chart, size: 68, color: iconColor),
        ],
      ),
    );
  }
}
