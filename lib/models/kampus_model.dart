/// Model kampus, sesuai struktur tabel `kampus` di database.
class Kampus {
  final int id;
  final String namaKampus;
  final String? kota;
  final String? akreditasi;
  final int? estimasiBiayaSemester;
  final String? jadwal; // reguler | fleksibel | keduanya
  final String? sumberData;

  const Kampus({
    required this.id,
    required this.namaKampus,
    this.kota,
    this.akreditasi,
    this.estimasiBiayaSemester,
    this.jadwal,
    this.sumberData,
  });

  factory Kampus.fromMap(Map<String, dynamic> map) {
    return Kampus(
      id: map['id'] as int,
      namaKampus: map['nama_kampus'] as String,
      kota: map['kota'] as String?,
      akreditasi: map['akreditasi'] as String?,
      estimasiBiayaSemester: map['estimasi_biaya_semester'] as int?,
      jadwal: map['jadwal'] as String?,
      sumberData: map['sumber_data'] as String?,
    );
  }

  /// Label biaya siap tampil, contoh: "Rp4.500.000 / semester".
  String get labelBiaya {
    final biaya = estimasiBiayaSemester;
    if (biaya == null) return 'Biaya belum tersedia';
    final teks = biaya.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
        );
    return 'Rp$teks / semester';
  }
}
