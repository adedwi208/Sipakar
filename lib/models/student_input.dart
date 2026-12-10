class StudentInput {
  final String nama;
  final double penghasilanAyah;
  final double penghasilanIbu;
  final double nilaiRaport;
  final int jumlahTanggungan;
  final double minat;
  final double kesediaanLuarKota;

  const StudentInput({
    required this.nama,
    required this.penghasilanAyah,
    required this.penghasilanIbu,
    required this.nilaiRaport,
    required this.jumlahTanggungan,
    required this.minat,
    required this.kesediaanLuarKota,
  });

  double get totalPenghasilanOrtu => penghasilanAyah + penghasilanIbu;
}
