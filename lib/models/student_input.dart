class StudentInput {
  final String nama;
  final List<int> jawabanMinat;
  final double nilaiRaport;
  final double pendapatanGabungan;
  final int jumlahTanggungan;
  final String jurusanDiminati;
  final double kemampuanBiaya;
  final String pilihanJadwal;
  final bool bersediaKsk;

  const StudentInput({
    required this.nama,
    required this.jawabanMinat,
    required this.nilaiRaport,
    required this.pendapatanGabungan,
    required this.jumlahTanggungan,
    required this.jurusanDiminati,
    required this.kemampuanBiaya,
    required this.pilihanJadwal,
    required this.bersediaKsk,
  });

  double get skorMinat => jawabanMinat.isEmpty
      ? 0
      : jawabanMinat.reduce((a, b) => a + b) / jawabanMinat.length;
}
