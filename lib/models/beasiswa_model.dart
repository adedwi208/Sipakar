/// Model beasiswa, sesuai struktur tabel `beasiswa` di database.
class Beasiswa {
  final int id;
  final String namaBeasiswa;
  final String? jenis; // sumber: pemerintah | swasta/yayasan | dll
  final String? penyelenggara;
  final String? syaratRingkas;
  final String? sumberData;

  const Beasiswa({
    required this.id,
    required this.namaBeasiswa,
    this.jenis,
    this.penyelenggara,
    this.syaratRingkas,
    this.sumberData,
  });

  factory Beasiswa.fromMap(Map<String, dynamic> map) {
    return Beasiswa(
      id: map['id'] as int,
      namaBeasiswa: map['nama_beasiswa'] as String,
      jenis: map['jenis'] as String?,
      penyelenggara: map['penyelenggara'] as String?,
      syaratRingkas: map['syarat_ringkas'] as String?,
      sumberData: map['sumber_data'] as String?,
    );
  }
}
