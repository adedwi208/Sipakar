class StudentInput {
  final String nama;
  final List<int> jawabanMinat;
  final double nilaiRaport;
  final double pendapatanGabungan;
  final int jumlahTanggungan;

  const StudentInput({
    required this.nama,
    required this.jawabanMinat,
    required this.nilaiRaport,
    required this.pendapatanGabungan,
    required this.jumlahTanggungan,
  });

  double get skorMinat => jawabanMinat.isEmpty
      ? 0
      : jawabanMinat.reduce((a, b) => a + b) / jawabanMinat.length;
}
