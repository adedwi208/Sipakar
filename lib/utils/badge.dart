import 'package:flutter/material.dart';

// Warna badge inisial, dipilih deterministik dari id supaya satu kampus
// atau beasiswa selalu memakai warna yang sama di semua layar.
const List<Color> _paletBadge = [
  Color(0xFF3157C8),
  Color(0xFF1E5AA8),
  Color(0xFF2E7D32),
  Color(0xFF1565C0),
  Color(0xFF00897B),
  Color(0xFFA67C37),
  Color(0xFFF2B705),
  Color(0xFFC62828),
  Color(0xFFF59E0B),
  Color(0xFF7C3AED),
];

Color warnaBadge(int id) => _paletBadge[id % _paletBadge.length];

// Inisial dari nama: huruf pertama dari maksimal 3 kata pertama
// (isi tanda kurung dibuang). Akronim pendek di awal dipakai apa adanya.
// Contoh: 'Universitas Gadjah Mada' -> 'UGM',
// 'Institut Teknologi Bandung' -> 'ITB', 'KIP Kuliah' -> 'KIP',
// 'Beasiswa Unggulan' -> 'BU'.
String inisialDariNama(String nama) {
  final bersih = nama.replaceAll(RegExp(r'\([^)]*\)'), ' ');
  final kata = bersih.split(' ').where((k) => k.isNotEmpty).toList();
  if (kata.isEmpty) return '?';
  final pertama = kata.first;
  final adalahAkronim = pertama.length >= 2 &&
      pertama.length <= 4 &&
      pertama == pertama.toUpperCase() &&
      !RegExp(r'[^A-Z]').hasMatch(pertama);
  if (adalahAkronim) return pertama;
  return kata.take(3).map((k) => k[0].toUpperCase()).join();
}
