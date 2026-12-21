

import 'fuzzy_sugeno.dart';

class KonfigFc {
  static const double minatTinggiMin = 3.5;
  static const double minatRendahMaks = 2.5;
  static const double nilaiTinggiMin = 82.5;
  static const double pendapatanRendahMaksJuta = 2.0;
  static const double tanggunganBanyakMin = 5.5;

  /// "Kemampuan biaya terbatas" (FC03) tidak punya padanan di draft.
  /// Default: pendapatan fuzzy <= 2,5 juta.
  static const double biayaTerbatasPendapatanMaksJuta = 2.5;
}

class FaktaSiswa {
  final double skorMinat;
  final double nilaiRaport;
  final double pendapatanFuzzy; // juta/bulan, maks 5
  final double tanggunganFuzzy; // 1-7
  final bool? kemampuanBiayaTerbatas; // menimpa tebakan KonfigFc

  const FaktaSiswa({
    required this.skorMinat,
    required this.nilaiRaport,
    required this.pendapatanFuzzy,
    required this.tanggunganFuzzy,
    this.kemampuanBiayaTerbatas,
  });
}

class BeasiswaInput {
  final int? id;
  final String namaBeasiswa;
  final String? jenis; // di seed: 'pemerintah', 'swasta', dst

  const BeasiswaInput({this.id, required this.namaBeasiswa, this.jenis});
}

class KampusInput {
  final int? id;
  final String namaKampus;
  final String? akreditasi;
  final int? estimasiBiayaSemester;
  final String? jadwal; // 'reguler' / 'fleksibel' / 'keduanya'
  final double? jarakKm; // belum ada di schema; boleh null
  final List<String> programStudi; // hasil join kampus_program_studi
  final List<BeasiswaInput> beasiswa; // hasil join kampus_beasiswa

  const KampusInput({
    this.id,
    required this.namaKampus,
    this.akreditasi,
    this.estimasiBiayaSemester,
    this.jadwal,
    this.jarakKm,
    this.programStudi = const [],
    this.beasiswa = const [],
  });
}

class KandidatKampus {
  final int? kampusId;
  final String namaKampus;
  final double? jarakKm;
  final int? estimasiBiayaSemester;
  final String? akreditasi;
  final bool? jadwalCocok;
  final bool lolosFc05Penuh;
  final List<String> perluVerifikasi;
  final List<BeasiswaInput> beasiswaBerpotensi;
  int peringkat;

  KandidatKampus({
    required this.kampusId,
    required this.namaKampus,
    required this.jarakKm,
    required this.estimasiBiayaSemester,
    required this.akreditasi,
    required this.jadwalCocok,
    required this.lolosFc05Penuh,
    required this.perluVerifikasi,
    required this.beasiswaBerpotensi,
    this.peringkat = 0,
  });
}

class HasilFc {
  final List<String> aturanMenyala;
  final List<String> perluDiperiksa;
  final List<String> kesimpulan;
  final List<KandidatKampus> kandidat;
  final String status;

  const HasilFc({
    required this.aturanMenyala,
    required this.perluDiperiksa,
    required this.kesimpulan,
    required this.kandidat,
    required this.status,
  });
}

String _norm(String? teks) =>
    (teks ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Kategori fungsional beasiswa untuk FC06, diturunkan dari nama + jenis.
/// Mengembalikan 'kebutuhan ekonomi', 'prestasi', atau 'lainnya'.
String kategoriBeasiswa(BeasiswaInput b) {
  final teks = '${_norm(b.namaBeasiswa)} ${_norm(b.jenis)}';
  if (teks.contains('kip') ||
      teks.contains('ekonomi') ||
      teks.contains('kebutuhan') ||
      teks.contains('bantuan')) {
    return 'kebutuhan ekonomi';
  }
  if (teks.contains('prestasi') || teks.contains('unggulan')) {
    return 'prestasi';
  }
  return 'lainnya';
}

bool _jenisBeasiswaCocok(BeasiswaInput b, List<String> aturanMenyala) {
  final kategori = kategoriBeasiswa(b);
  if ((aturanMenyala.contains('FC01') || aturanMenyala.contains('FC03')) &&
      kategori == 'kebutuhan ekonomi') {
    return true;
  }
  if (aturanMenyala.contains('FC02') && kategori == 'prestasi') {
    return true;
  }
  return false;
}

/// Jadwal yang sesuai hasil fuzzy: Kuliah Sambil Kerja diarahkan ke
/// jadwal fleksibel, Kuliah diarahkan ke jadwal reguler. Null berarti
/// data jadwal kampus belum tersedia.
bool? _jadwalSesuaiHasil(bool ksk, String? jadwalKampus) {
  if (jadwalKampus == null) return null;
  if (jadwalKampus == 'keduanya') return true;
  return ksk ? jadwalKampus == 'fleksibel' : jadwalKampus == 'reguler';
}

const Map<String, int> _rankAkreditasi = {
  'A': 0,
  'UNGGUL': 0,
  'B': 1,
  'BAIK SEKALI': 1,
  'C': 2,
  'BAIK': 2,
};

/// Jalankan FC01-FC06. Beasiswa selalu dirumuskan sebagai potensi yang
/// dapat diajukan; keputusan akhir ada pada penyelenggara (Bab 9.4).
HasilFc jalankanFc(
  FaktaSiswa fakta,
  HasilFuzzy hasilFuzzy,
  List<KampusInput> daftarKampus,
) {
  final rekomendasi = hasilFuzzy.rekomendasiFuzzy;
  final seri = rekomendasi.endsWith('(seri)');
  final kuliahAtauKsk = rekomendasi.startsWith('Kuliah');
  final ksk = rekomendasi.contains('Kuliah Sambil Kerja');
  final bekerjaDominan = rekomendasi == 'Bekerja';

  final menyala = <String>[];
  final diperiksa = <String>[];
  final kesimpulan = <String>[];

  void catat(String kode, String teks) {
    menyala.add(kode);
    kesimpulan.add('$kode: $teks');
  }

  // FC01: Kuliah/KSK + pendapatan rendah + tanggungan banyak
  if (kuliahAtauKsk) {
    if (fakta.pendapatanFuzzy <= KonfigFc.pendapatanRendahMaksJuta &&
        fakta.tanggunganFuzzy > KonfigFc.tanggunganBanyakMin) {
      catat('FC01',
          'Berpotensi mengajukan KIP Kuliah / bantuan kebutuhan ekonomi '
          '(keputusan akhir penyelenggara).');
    } else if (muPendapatan(fakta.pendapatanFuzzy)[-1]! > 0 &&
        muTanggungan(fakta.tanggunganFuzzy)[1]! > 0) {
      diperiksa.add('FC01');
    }
  }

  // FC02: minat tinggi + nilai tinggi
  if (fakta.skorMinat > KonfigFc.minatTinggiMin &&
      fakta.nilaiRaport > KonfigFc.nilaiTinggiMin) {
    catat('FC02',
        'Berpotensi mengajukan beasiswa prestasi akademik '
        '(keputusan akhir penyelenggara).');
  } else if (muMinat(fakta.skorMinat)[1]! > 0 &&
      muNilai(fakta.nilaiRaport)[1]! > 0) {
    diperiksa.add('FC02');
  }

  // FC03: KSK + kemampuan biaya terbatas
  final terbatas = fakta.kemampuanBiayaTerbatas ??
      (fakta.pendapatanFuzzy <=
          KonfigFc.biayaTerbatasPendapatanMaksJuta);
  if (ksk && terbatas) {
    catat('FC03',
        'Prioritaskan kampus berbiaya terjangkau dan/atau fleksibel '
        'serta bantuan biaya pendidikan.');
  } else if (ksk && muPendapatan(fakta.pendapatanFuzzy)[-1]! > 0) {
    diperiksa.add('FC03');
  }

  // FC04: Bekerja persen terbesar -> rekomendasi kampus tidak
  // ditampilkan. Kampus hanya direkomendasikan bila Kuliah atau
  // Kuliah Sambil Kerja yang terbesar.
  if (bekerjaDominan) {
    final minatRendah = fakta.skorMinat < KonfigFc.minatRendahMaks;
    catat('FC04',
        minatRendah
            ? 'Rekomendasi bekerja dahulu + pendampingan guru BK; kampus '
                'tidak dipaksakan.'
            : 'Rekomendasi bekerja dahulu; kampus tidak ditampilkan.');
    return HasilFc(
      aturanMenyala: menyala,
      perluDiperiksa: diperiksa,
      kesimpulan: kesimpulan,
      kandidat: const [],
      status: minatRendah ? 'perlu pendampingan guru BK' : 'bekerja dahulu',
    );
  }

  // FC05: rekomendasi kampus ditentukan otomatis dari hasil fuzzy dan
  // fakta penilaian, tanpa pilihan jurusan, batas biaya, atau jadwal
  // dari pengguna. Semua kampus menjadi kandidat, lalu diperingkat.
  final kandidat = <KandidatKampus>[];
  for (final kampus in daftarKampus) {
    final belumDiketahui = <String>[
      if (kampus.estimasiBiayaSemester == null) 'biaya',
      if (kampus.akreditasi == null) 'akreditasi',
    ];
    kandidat.add(KandidatKampus(
      kampusId: kampus.id,
      namaKampus: kampus.namaKampus,
      jarakKm: kampus.jarakKm,
      estimasiBiayaSemester: kampus.estimasiBiayaSemester,
      akreditasi: kampus.akreditasi,
      jadwalCocok: _jadwalSesuaiHasil(ksk, kampus.jadwal),
      lolosFc05Penuh: belumDiketahui.isEmpty,
      perluVerifikasi: belumDiketahui,
      // FC06: tempelkan beasiswa yang kategorinya sesuai fakta siswa.
      beasiswaBerpotensi: kampus.beasiswa
          .where((b) => _jenisBeasiswaCocok(b, menyala))
          .toList(),
    ));
  }
  if (kandidat.isNotEmpty) menyala.add('FC05');
  if (kandidat.any((k) => k.beasiswaBerpotensi.isNotEmpty)) {
    menyala.add('FC06');
  }

  // Perangkingan otomatis: bila kondisi ekonomi terbatas, beasiswa
  // berpotensi dan biaya terendah didahulukan. Bila tidak terbatas,
  // akreditasi dan beasiswa berpotensi didahulukan, lalu biaya.
  final ekonomiTerbatas = terbatas ||
      fakta.pendapatanFuzzy <= KonfigFc.pendapatanRendahMaksJuta ||
      fakta.tanggunganFuzzy > KonfigFc.tanggunganBanyakMin;
  kandidat.sort((a, b) {
    int cmp<T extends Comparable<T>>(T x, T y) => x.compareTo(y);
    int rankAkreditasi(KandidatKampus k) =>
        _rankAkreditasi[_norm(k.akreditasi).toUpperCase()] ?? 3;
    var c = cmp(a.lolosFc05Penuh ? 0 : 1, b.lolosFc05Penuh ? 0 : 1);
    if (c != 0) return c;
    c = cmp((a.jadwalCocok ?? false) ? 0 : 1,
        (b.jadwalCocok ?? false) ? 0 : 1);
    if (c != 0) return c;
    if (ekonomiTerbatas) {
      c = cmp(-a.beasiswaBerpotensi.length, -b.beasiswaBerpotensi.length);
      if (c != 0) return c;
      c = cmp(a.estimasiBiayaSemester ?? 1 << 62,
          b.estimasiBiayaSemester ?? 1 << 62);
      if (c != 0) return c;
      return cmp(rankAkreditasi(a), rankAkreditasi(b));
    }
    c = cmp(rankAkreditasi(a), rankAkreditasi(b));
    if (c != 0) return c;
    c = cmp(-a.beasiswaBerpotensi.length, -b.beasiswaBerpotensi.length);
    if (c != 0) return c;
    return cmp(a.estimasiBiayaSemester ?? 1 << 62,
        b.estimasiBiayaSemester ?? 1 << 62);
  });
  for (var i = 0; i < kandidat.length; i++) {
    kandidat[i].peringkat = i + 1;
  }

  final String status;
  if (seri) {
    status = 'seri - dibahas dengan guru BK';
  } else if (kandidat.isEmpty) {
    status = 'perlu pendampingan guru BK'; // Bab 9.4: jangan paksakan
  } else if (!kandidat.any((k) => k.lolosFc05Penuh)) {
    status = 'kandidat perlu verifikasi data kampus';
  } else {
    status = 'direkomendasikan';
  }

  return HasilFc(
    aturanMenyala: menyala,
    perluDiperiksa: diperiksa,
    kesimpulan: kesimpulan,
    kandidat: kandidat,
    status: status,
  );
}

/// Petakan hasil FC ke baris tabel rekomendasi (satu beasiswa per baris).
/// Bila tidak ada kandidat, satu baris kampus_id null berstatus
/// pendampingan, sesuai kamus data Bab 13.4.
List<Map<String, Object?>> barisRekomendasi(int hasilId, HasilFc hasilFc) {
  if (hasilFc.kandidat.isEmpty) {
    return [
      {
        'hasil_id': hasilId,
        'kampus_id': null,
        'beasiswa_id': null,
        'peringkat': null,
        'status': hasilFc.status,
        'catatan_bk': null,
      },
    ];
  }
  final baris = <Map<String, Object?>>[];
  for (final k in hasilFc.kandidat) {
    final daftar = k.beasiswaBerpotensi.isEmpty
        ? const <BeasiswaInput?>[null]
        : k.beasiswaBerpotensi.cast<BeasiswaInput?>();
    for (final b in daftar) {
      baris.add({
        'hasil_id': hasilId,
        'kampus_id': k.kampusId,
        'beasiswa_id': b?.id,
        'peringkat': k.peringkat,
        'status': hasilFc.status,
        'catatan_bk': null,
      });
    }
  }
  return baris;
}
